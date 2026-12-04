{ inputs, ... }: {
  flake.nixosModules.shokai = { pkgs, ... }: {
    imports = [ inputs.shokai.nixosModules.default ];
    programs.shokai.enable = true;
    # No display here: only the command line and the MCP server, which build
    # much faster and pull in no graphics libraries
    programs.shokai.gui = false;

    # This nixpkgs' cargo setup hook exports LIBSQLITE3_SYS_USE_PKG_CONFIG=1,
    # so rusqlite links the system sqlite even with its "bundled" feature, and
    # shokai's package doesn't list sqlite. Drop this once that is fixed
    # upstream (packaging/nix/package.nix in the shokai repo).
    programs.shokai.package =
      inputs.shokai.packages.${pkgs.stdenv.hostPlatform.system}.shokai-cli.overrideAttrs (old: {
        buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.sqlite ];
      });
  };
}
