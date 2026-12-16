{ pkgs, ... }:

{
  # Enable IP forwarding
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
  };

  # Open UDP port 51100
  networking.firewall.allowedUDPPorts = [ 51100 ];
  networking.nat = {
    enable = true;
    externalInterface = "enp8s0";
    internalInterfaces = [ "wg-countr" ];
  };

  networking.firewall.extraCommands = ''
    iptables -A FORWARD -i wg-countr -o wg-countr -j ACCEPT
  '';

  networking.wireguard.interfaces = {
    # WireGuard configuration
    wg-countr = {
      # IPv4 for normal clients + ULA for IPv6-only clients (NAT64 target)
      ips = [
        "198.222.0.1/24"
        "fd00:198:222::1/64"
      ];
      listenPort = 51100;

      # Load the key dynamically from file at runtime
      privateKeyFile = "/wireguard/server_private.key";


      peers = [
        {
          # countr
          publicKey = "fqx8ZDgNxgkd1uAQQzCkYJZPvZiGVsNZa3TwGk4fiQw=";
          allowedIPs = [ "198.222.0.2/32" ];
        }
        {
          # BOTAndroid
          publicKey = "8D8OdmzOvhRRR72hiVUaLKzAC0GxJE5tC/T2GIXDtTo=";
          allowedIPs = [ "198.222.0.3/32" ];
        }
        {
          # Desk
          publicKey = "4NyKWZrATqdLua/M70C20QfOafvxKgRAW1innXPZ7kE=";
          allowedIPs = [ "198.222.0.4/32" ];
        }
        {
          # Metal
          publicKey = "mMytrR7pw3UPYl2xfudYvVNCPzlbr+RztJZOtb3ha1U=";
          allowedIPs = [ "198.222.0.5/32" ];
        }
        {
          # botlap
          publicKey = "Ff/tkxudfdKANmMHzwP4GI9MyxyXgbZDYihRdIk1Um8=";
          allowedIPs = [ "198.222.0.6/32" ];
        }
        {
          # botsnap (Acer Aspire 14 AI, nixos-botsnap modules/wg-countr.nix)
          publicKey = "N1+F1Hy8FmRG9Aoq88PnleqR+L69K2lk3vv+DJ4U6R4=";
          allowedIPs = [ "198.222.0.8/32" ];
        }
        {
          # android (IPv6-only carrier, reaches the v4 LAN through NAT64)
          publicKey = "EjDVHY+71AETQL0pmI0X3Ko0ii9+J8cXkguYA6uoICY=";
          allowedIPs = [
            "198.222.0.7/32"
            "fd00:198:222::7/128"
          ];
        }
      ];
    };
  };
}
