{ pkgs, ... }:
{
  networking.firewall.allowedTCPPorts = [ 111 2049 4045 1110 ];
  networking.firewall.allowedUDPPorts = [ 111 2049 4045 1110 ];

  services.nfs.server = {
    enable = true;
    exports = ''
      /downloads 192.168.50.0/24(rw,sync,no_subtree_check,no_root_squash,insecure,crossmnt)
    '';
  };

  # /downloads is a late-appearing disk. Make sure the export is built from
  # the mounted filesystem rather than the bare mountpoint, and rebuild it
  # whenever the mount is (re)started.
  systemd.services.nfs-server = {
    wants = [ "downloads.mount" ];
    after = [ "downloads.mount" ];
  };

  systemd.services.nfs-reexport-downloads = {
    description = "Re-export NFS shares after /downloads is mounted";
    wantedBy = [ "downloads.mount" ];
    requires = [ "downloads.mount" ];
    after = [ "downloads.mount" "nfs-server.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.nfs-utils}/bin/exportfs -ra";
    };
  };
}
