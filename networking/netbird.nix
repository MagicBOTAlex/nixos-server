{ pkgs, ... }:
let
  # nixpkgs pinned in flake.lock ships NetBird 0.83.2; ML-KEM post-quantum
  # key exchange requires client >= 0.85.0. Override just the client package
  # with the upstream v0.85.1 source/hashes from nixpkgs master.
  netbird-0_85_1 = pkgs.netbird.overrideAttrs (finalAttrs: previousAttrs: {
    version = "0.85.1";
    src = pkgs.fetchFromGitHub {
      owner = "netbirdio";
      repo = "netbird";
      tag = "v${finalAttrs.version}";
      hash = "sha256-2YULryoX6N0mqUV6hGZ2ThXb/0i4RPntmjA27CbihCU=";
    };
    vendorHash = "sha256-HooQ/3G0dgKlLw8aBdF4hznLjBC8DxdVw/4HJH8WPIE=";
  });
in
{
  # NetBird client acting as the high-kube routing peer on botserver.
  # The peer is enrolled out-of-band with a setup key; this module installs
  # the 0.85.1 client, enables routing (IP forwarding / loose rp_filter) and
  # turns on permissive hybrid X25519 + ML-KEM-1024 post-quantum key exchange.
  services.netbird = {
    enable = true;
    package = netbird-0_85_1;
    useRoutingFeatures = "both";
    clients.default = {
      # 51820 is already bound by a pre-existing WireGuard service on this host.
      port = 51830;
      interface = "wt0";
      environment = {
        NB_ENABLE_PQ_MLKEM = "true";
        NB_PQ_MLKEM_STRICT = "false";
      };
      config = {
        # Routing peer must not rewrite DNS on the botserver host.
        DisableDNS = true;
        DisableAutoConnect = false;
      };
    };
  };

  # Embedded STUN runs in the netbird-server pod with hostPort 3478/udp.
  networking.firewall.allowedUDPPorts = [ 3478 ];
}
