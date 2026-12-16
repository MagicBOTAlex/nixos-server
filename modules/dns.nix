{ config, pkgs, ... }:

{
  # Enable and configure Dnsmasq using the nixos module interface
  services.dnsmasq = {
    enable = true;

    settings = {
      # Keep local domain queries within the local DNS
      local = "/deprived.internal/";
      domain = "deprived.internal";

      listen-address = [
        "127.0.0.1"
        "192.168.50.82"
        "fd00:198:222::1" # wg-countr ULA, for IPv6-only clients
      ];

      # Use bind-dynamic instead of bind-interfaces to prevent startup race conditions
      bind-dynamic = true;

      # Map subdomains to the designated IP address
      address = [
        # "/sonarr.deprived.internal/192.168.50.82"
        "/theoriarr.deprived.internal/192.168.50.82"
        "/zendar.deprived.internal/192.168.50.82"
        # "/radarr.deprived.internal/192.168.50.82"
        "/prowlarr.deprived.internal/192.168.50.82"
        "/qbit.deprived.internal/192.168.50.82"
        "/jelly.deprived.dev/192.168.50.82"
        "/seer.deprived.dev/192.168.50.82"
        "/ha.deprived.dev/192.168.50.82"
        # Public-style SSH hostname maps to the botmain worker on the LAN
        "/ssh.deprived.dev/192.168.50.58"
        # Local mirror of hrtcafe.net (matches www. and other subdomains too)
        "/hrtcafe.net/192.168.50.82"
        # Local mirror of voixceleste.cc (matches www. and other subdomains too)
        "/voixceleste.cc/192.168.50.82"
        # Send all LAN *.deprived.dev lookups directly to the local Caddy edge
        # (botserver) instead of hairpinning through the router's public IP.
        # New wildcard Caddy->Traefik apps work automatically.
        "/deprived.dev/192.168.50.82"
      ];

      # Upstream DNS servers for internet queries. More-specific server entries
      # below override the broad /deprived.dev/ local address wildcard for
      # hostnames that intentionally point at other servers or Cloudflare proxy.
      server = [
        "1.1.1.1"
        "1.0.0.1"

        # Explicit non-local / proxied hostnames and wildcard subzones
        "/argocd.deprived.dev/1.1.1.1"
        "/ceph.deprived.dev/1.1.1.1"
        "/clash.deprived.dev/1.1.1.1"
        "/dev.deprived.dev/1.1.1.1"
        "/git.deprived.dev/1.1.1.1"
        "/gtnh.deprived.dev/1.1.1.1"
        "/k8s-test.deprived.dev/1.1.1.1"
        "/mc.deprived.dev/1.1.1.1"
        "/netbird.deprived.dev/1.1.1.1"
        "/os.dws.deprived.dev/1.1.1.1"
        "/plane.deprived.dev/1.1.1.1"
        "/slack-control.deprived.dev/1.1.1.1"
        "/ssnorre.deprived.dev/1.1.1.1"
        "/traefik.deprived.dev/1.1.1.1"
        "/vault.deprived.dev/1.1.1.1"
        "/zcol.deprived.dev/1.1.1.1"
        "/zcollection.deprived.dev/1.1.1.1"
        "/zhenlink.deprived.dev/1.1.1.1"
        "/_dmarc.deprived.dev/1.1.1.1"
        "/purelymail1._domainkey.deprived.dev/1.1.1.1"
        "/purelymail2._domainkey.deprived.dev/1.1.1.1"
        "/purelymail3._domainkey.deprived.dev/1.1.1.1"
      ];
    };
  };

  # Open port 53 (UDP/TCP) in the firewall to accept queries from other devices
  networking.firewall = {
    allowedUDPPorts = [ 53 ];
    allowedTCPPorts = [ 53 ];
  };
}
