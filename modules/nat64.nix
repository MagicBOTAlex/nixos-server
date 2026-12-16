{ config, pkgs, ... }:

# Stateful NAT64 (RFC 6146) for the wg-countr tunnel, so IPv6-only clients
# (Android on an IPv6-only carrier) can reach the IPv4 LAN.
#
#   phone -> fd00:198:222::1 (tunnel) / 64:ff9b::c0a8:3201
#         -> jool -> 192.168.50.1 on enp8s0, source 192.168.50.82
#         -> reply back through jool -> phone
#
# 64:ff9b::/96 is the well-known prefix, which is also the prefix Android's
# CLAT uses, so plain IPv4 literals ("192.168.50.1") from the phone work too.
# The tunnel IPv6 addressing lives in modules/countr-wg.nix.

let
  nat64Prefix = "64:ff9b::/96";
  instance = "default";

  # Empty pool4 makes jool use *every* global IPv4 address on the box
  # (including the docker bridges), so pin it to the LAN address.
  pool4 = "192.168.50.82";
  portRange = "61001-65535"; # above the ephemeral range (32768-61000)
in
{
  boot.kernelModules = [ "jool" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.jool ];

  environment.systemPackages = [ pkgs.jool-cli ];

  systemd.services.jool-nat64 = {
    description = "Jool stateful NAT64 for wg-countr";
    wantedBy = [ "multi-user.target" ];
    wants = [ "systemd-modules-load.service" ];
    after = [ "systemd-modules-load.service" "network.target" ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "jool-nat64-up" ''
        set -eu
        ${pkgs.jool-cli}/bin/jool instance add --netfilter --pool6 ${nat64Prefix} ${instance} || true
        ${pkgs.jool-cli}/bin/jool pool4 add --tcp  ${pool4} ${portRange} || true
        ${pkgs.jool-cli}/bin/jool pool4 add --udp  ${pool4} ${portRange} || true
        ${pkgs.jool-cli}/bin/jool pool4 add --icmp ${pool4} ${portRange} || true
      '';
      ExecStop = "${pkgs.jool-cli}/bin/jool instance remove ${instance}";
    };
  };
}
