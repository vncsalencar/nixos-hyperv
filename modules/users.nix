{ ... }: {
  flake.nixosModules.users = { pkgs, lib, ... }: let
    # Extra accounts come from a local file that is deliberately untracked
    # (.gitignore), so their names stay out of this public repo. One username
    # per line; blank lines and lines starting with "#" are skipped.
    #
    # An untracked file isn't part of the flake source, so it is read by its
    # absolute path, which only works with impure evaluation:
    #   nixos-rebuild switch --impure --flake /etc/nixos#nixos
    # Without --impure, or with the file missing, the list is empty and only
    # vncs is created.
    extraUsersFile = "/etc/nixos/extra-users.txt";
    extraUsers =
      if builtins.pathExists extraUsersFile then
        lib.unique (lib.filter
          (name: name != "" && !lib.hasPrefix "#" name && name != "vncs")
          (map lib.trim (lib.splitString "\n" (builtins.readFile extraUsersFile))))
      else
        [ ];
  in {
    users.defaultUserShell = pkgs.zsh;

    users.users = {
      vncs = {
        isNormalUser = true;
        description = "Vini";
        uid = 1000; # pinned so file ownership stays stable across reinstalls
        extraGroups = [ "networkmanager" "wheel" ];
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = [
          # TODO: paste vncs SSH public key(s) here
          # "ssh-ed25519 AAAA... vncs@host"
        ];
      };
    } // lib.genAttrs extraUsers (_: {
      isNormalUser = true;
      shell = pkgs.zsh;
      # no wheel; note that docker group membership is root-equivalent
      extraGroups = [ "networkmanager" "docker" ];
    });

    # empty entries, so the shared home modules (modules/home.nix) apply
    home-manager.users = lib.genAttrs extraUsers (_: { });
  };
}
