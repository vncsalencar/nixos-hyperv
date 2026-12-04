{ ... }: {
  flake.nixosModules.dev = { pkgs, ... }: {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    # Lets dynamically-linked, non-Nix-packaged binaries run unmodified
    # (e.g. Zed's auto-downloaded rust-analyzer). See nix.dev/permalink/stub-ld.
    programs.nix-ld.enable = true;
    programs.mosh.enable = true;

    environment.systemPackages = with pkgs; [
      devenv
      devbox
      process-compose
      railway
      gh
      heroku

      # C/C++ toolchain: gcc (also provides `cc`, `g++`, `c++`).
      gcc
      gnumake
    ];
  };
}
