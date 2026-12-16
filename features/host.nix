# Assembly layer: declares the concrete host and which features it is made of.
{
  self,
  inputs,
  ...
}:
{
  flake.nixosConfigurations.botkube = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };

    modules = [
      # import legacy configuration and modules
      ../configuration.nix

      inputs.microvm.nixosModules.host

      # home manager part 2
      inputs.home-manager.nixosModules.default

      inputs.nix-index-database.nixosModules.nix-index

      { programs.nix-index-database.comma.enable = true; }

      self.modules.nixos.high-kube
      self.modules.nixos.high-kube-longhorn
      self.modules.nixos.thermal
    ];
  };
}
