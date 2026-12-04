{ ... }: {
  flake.nixosModules.hyperv = {
    virtualisation.hypervGuest.enable = true;
  };
}
