{ pkgs, ... }: {
  # services.caddy = { enable = true; };

  security.acme.acceptTerms = true;
  security.acme.defaults.email = "zhen@deprived.dev";
  networking.firewall.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;
  systemd.network.wait-online.anyInterface = true;


  networking.useNetworkd = true;
  networking.useDHCP = false;

  systemd.network.enable = true;
  systemd.network.networks."10-enp8s0" = {
    matchConfig.Name = "enp8s0";
    networkConfig.DHCP = "ipv4";
    dhcpV4Config.UseRoutes = true;
  };

  # NixOS containers assign their host-side veth address themselves in the
  # container's post-start hook (ip addr add 192.168.100.10 ...). systemd's
  # default 80-container-ve.network also matches ve-* links, gives them a
  # random /28, and flushes that static address whenever networkd restarts,
  # which breaks container port forwarding (e.g. static-server on 6233).
  # Keep container veths unmanaged.
  systemd.network.networks."10-ve-containers" = {
    matchConfig = {
      Kind = "veth";
      Name = "ve-*";
    };
    linkConfig.Unmanaged = true;
  };

  boot.kernel.sysctl = {
    "net.ipv6.conf.all.forwarding" = 1;
    "net.ipv6.conf.default.forwarding" = 1;
    "net.ipv6.conf.all.accept_ra" = 2;
    "net.ipv6.conf.default.accept_ra" = 2;
  };

  networking.firewall = {

    trustedInterfaces = [ "wpan0" ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true; # Allows hostname resolution via mDNS (IPv4)
    nssmdns6 = true; # Allows hostname resolution via mDNS (IPv6)
    openFirewall = true; # Automatically opens UDP port 5353
  };
}
