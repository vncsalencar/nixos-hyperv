{ config, inputs, ... }: {
  flake.nixosConfigurations.nixos = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };
    modules = (builtins.attrValues config.flake.nixosModules) ++ [
      ../hardware-configuration.nix
      inputs.home-manager.nixosModules.home-manager
    ];
  };
}
