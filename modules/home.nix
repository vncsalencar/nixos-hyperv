{ ... }: {
  flake.nixosModules.home = { pkgs, inputs, ... }: let
    system = pkgs.stdenv.hostPlatform.system;
    # ctrl+g in claude opens $VISUAL; point it at helix (bare `hx` so a
    # locally-built one earlier in PATH still wins)
    claudeCode = pkgs.symlinkJoin {
      name = "claude-code";
      paths = [ inputs.claude-code-nix.packages.${system}.claude-code ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/claude --set VISUAL hx
      '';
    };
    codex = inputs.codex-cli-nix.packages.${system}.codex;
  in {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;

    home-manager.sharedModules = [
      ({ pkgs, config, ... }: {
        home.stateVersion = "26.11";

        # generates ~/.zshrc, suppressing the new-user wizard
        home.sessionVariables = {
          COLORTERM = "truecolor";
        };

        home.sessionPath = [ "$HOME/.local/bin" ];

        programs.zsh = {
          enable = true;
          oh-my-zsh = {
            enable = true;
            theme = "robbyrussell";
            plugins = [ "git" "sudo" "fzf" ];
          };
          shellAliases = {
            # --impure: modules/users.nix reads the untracked extra-users.txt
            switch = "sudo nixos-rebuild switch --impure --flake /etc/nixos#nixos";
            ls = "lsd";
            cat = "bat";
          };
        };

        programs.git = {
          enable = true;
          settings = {
            user.name = "Vinicius Alencar";
            user.email = "viniciusale4@gmail.com";
            init.defaultBranch = "main";
          };
        };

        # ghostty terminfo so SSH sessions from ghostty render correctly
        home.packages = [ pkgs.ghostty.terminfo claudeCode codex ];
      })
    ];

    home-manager.users.vncs = { };
  };
}
