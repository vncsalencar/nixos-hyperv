{ ... }: {
  flake.nixosModules.helix = { ... }: {
    home-manager.sharedModules = [
      {
        xdg.configFile."helix/config.toml".source = ../config/helix/config.toml;
        xdg.configFile."helix/themes/catppuccin_mocha_custom.toml".source = ../config/helix/themes/catppuccin_mocha_custom.toml;
      }
    ];
  };
}
