{ ... }: {
  flake.nixosModules.cli = { pkgs, ... }: {
    programs.nh = {
      enable = true;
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
