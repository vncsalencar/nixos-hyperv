{ ... }: {
  flake.nixosModules.nix-settings = {
    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nix.settings.trusted-users = [ "root" "@wheel" ];   # <-- add this line
    nixpkgs.config.allowUnfree = true;
    system.stateVersion = "26.11";
  };
}
