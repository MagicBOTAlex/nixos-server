{ ... }:
{
  # Performance-first thermal/undervolt profile for the Lenovo Legion
  # Y530-15ICH-1060 (Intel Core i5-8300H). Cooling is poor and the machine is
  # allowed to thermal-throttle around ~95C; the deeper undervolt buys more
  # frequency at the same thermal/power budget. Revisit power limits when the
  # replacement fans arrive.
  flake.modules.nixos.thermal =
    { pkgs, ... }:
    let
      cpuThermalTuning = pkgs.writeShellScript "cpu-thermal-tuning" ''
        set -eu
        RAPL=/sys/class/powercap/intel-rapl:0
        i=0
        while [ ! -w "$RAPL/constraint_0_power_limit_uw" ] && [ "$i" -lt 40 ]; do
          ${pkgs.coreutils}/bin/sleep 0.25
          i=$((i + 1))
        done

        # PL1 (long_term) 30 W, PL2 (short_term) 40 W.
        # Benchmarking on this machine: 30/40W was faster than 15/20W or 45/45W
        # under sustained 8-thread load because cooling is the real limit.
        # Written through kernel RAPL sysfs instead of intel-undervolt's MSR
        # 0x610 path, which the 6.18 kernel logs warnings about.
        echo 30000000 > "$RAPL/constraint_0_power_limit_uw"
        echo 40000000 > "$RAPL/constraint_1_power_limit_uw"

        # balance_performance benchmarked best for both multi- and single-core.
        for epp in /sys/devices/system/cpu/cpu[0-9]*/cpufreq/energy_performance_preference; do
          if [ -w "$epp" ]; then
            echo balance_performance > "$epp"
          fi
        done
      '';
    in
    {
      boot.kernelModules = [ "msr" "intel_rapl_msr" ];
      hardware.cpu.intel.updateMicrocode = true;

      environment.systemPackages = [ pkgs.intel-undervolt ];

      # Tested stable with stress-ng (all CPU methods, cache/stream, VM).
      # -120 CPU / -90 cache / -50 GPU / -50 SA was ~1.6% faster than the
      # previous -60/-60/-30/-30 profile under sustained load at 95C throttle.
      environment.etc."intel-undervolt.conf".text = ''
        enable no
        undervolt 0 'CPU' -120
        undervolt 1 'GPU' -50
        undervolt 2 'CPU Cache' -90
        undervolt 3 'System Agent' -50
        undervolt 4 'Analog I/O' 0
        interval 5000
        daemon undervolt:once
      '';

      systemd.services.intel-undervolt = {
        description = "Intel CPU undervolt daemon";
        wantedBy = [ "multi-user.target" ];
        wants = [ "systemd-modules-load.service" ];
        after = [ "systemd-modules-load.service" "local-fs.target" ];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${pkgs.intel-undervolt}/bin/intel-undervolt daemon";
          Restart = "always";
          RestartSec = 5;
        };
      };

      systemd.services.cpu-thermal-tuning = {
        description = "Apply CPU package power limits and EPP";
        wantedBy = [ "multi-user.target" ];
        wants = [ "systemd-modules-load.service" ];
        after = [ "systemd-modules-load.service" "local-fs.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${cpuThermalTuning}";
        };
      };
    };
}
