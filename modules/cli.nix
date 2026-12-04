{ ... }: {
  flake.nixosModules.cli = { pkgs, ... }: let
    # modules/users.nix reads the untracked extra-users.txt, which needs impure
    # evaluation; a pure `nh os switch` would silently drop those accounts.
    # programs.nh has no option for this, so add --impure to the build verbs.
    nhImpure = pkgs.symlinkJoin {
      name = "nh-impure";
      paths = [ pkgs.nh ];
      postBuild = ''
        rm $out/bin/nh
        cat > $out/bin/nh <<'EOF'
        #!${pkgs.runtimeShell}
        if [ "$1" = os ]; then
          case "$2" in
            switch|boot|test|build)
              verb=$2
              shift 2
              exec ${pkgs.nh}/bin/nh os "$verb" --impure "$@"
              ;;
          esac
        fi
        exec ${pkgs.nh}/bin/nh "$@"
        EOF
        chmod +x $out/bin/nh
      '';
      meta.mainProgram = "nh";
    };
  in {
    programs.nh = {
      enable = true;
      package = nhImpure;
      flake = "/etc/nixos";
      clean.enable = true;
    };

    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
    };

    environment.systemPackages = with pkgs; [
      git
      fzf
      ripgrep
      helix
      curl
      wget
      htop
      btop
      tree
      file
      unzip
      zip
      jq
      bat
      lsd
      tmux
      nodejs
    ];
  };
}
