{ config, pkgs, lib, ... }: {
  hardware.nvidia-container-toolkit = {
    enable = true;
    mount-nvidia-executables = true;
    mount-nvidia-docker-1-directories = true;
    extraArgs = [ "--device-name-strategy=uuid" ];
  };

  environment.systemPackages = with pkgs; [
    nvidia-docker
    (lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package)
    runc
  ];
  services.envfs.enable = true;

  # Explicit CDI-mode config.toml (NixOS only generates one via the deprecated
  # virtualisation.docker.enableNvidia option).
  environment.etc."nvidia-container-runtime/config.toml".text = ''
    disable-require = true
    supported-driver-capabilities = "compat32,compute,display,graphics,ngx,utility,video"
    [nvidia-container-cli]
    environment = []
    ldconfig = "@${lib.getExe' pkgs.glibc "ldconfig"}"
    load-kmods = true
    no-cgroups = false
    path = "${lib.getExe' pkgs.libnvidia-container "nvidia-container-cli"}"
    [nvidia-container-runtime]
    mode = "cdi"
    runtimes = ["docker-runc", "runc", "crun"]
    [nvidia-container-runtime-hook]
    path = "${lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package}/bin/nvidia-container-runtime-hook"
    skip-mode-detection = false
    [nvidia-ctk]
    path = "${lib.getExe' config.hardware.nvidia-container-toolkit.package "nvidia-ctk"}"
  '';
  environment.etc."nvidia-container-runtime/config.toml".mode = "0644";

  virtualisation.docker = {
    enable = true;

    daemon.settings = {
      features.cdi = true;
      runtimes.nvidia.path = "${lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package}/bin/nvidia-container-runtime";
    };

    extraOptions = ''
      --ipv6 
      --fixed-cidr-v6="fd00:ffff::/64"
    '';
  };

  # systemd.user.services.force-start-docker-containers = {
  #   description = "docker stupid, so this starts the docker composes";
  #
  #   wantedBy = [ "multi-user.target" ];
  #
  #   serviceConfig = {
  #     ExecStart = "/home/botserver/scripts/docker/up.sh";
  #     Type = "oneshot";
  #   };
  # };
}
