{ lib, pkgs, ... }:

{
  # Reverse path for the VPS: it dials us, and we NAT the tunnel subnet out the
  # LAN uplink so OpenAI/Anthropic traffic egresses this residential IP.
  # The VPS side routes only those domains here (fwmark 1 -> wg-home table).
  environment.systemPackages = [ pkgs.wireguard-tools ];

  networking.wireguard.interfaces.wg-eq = {
    ips = [ "10.66.0.2/24" ];
    privateKeyFile = "/home/botserver/.config/wireguard/wg-eq.key";
    peers = [
      {
        publicKey = "7Llm5Sh2imjJ5gJW5qo8jsdOFCeCGTIxntOAjCnOcV4=";
        endpoint = "54.39.100.233:51820";
        allowedIPs = [ "10.66.0.0/24" ];
        persistentKeepalive = 25;
      }
    ];
  };

  networking.nat.internalInterfaces = lib.mkAfter [ "wg-eq" ];
}
