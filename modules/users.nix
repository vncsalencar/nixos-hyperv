{ ... }: {
  flake.nixosModules.users = { pkgs, ... }: {
    users.defaultUserShell = pkgs.zsh;

    users.users.vncs = {
      isNormalUser = true;
      description = "Vini";
      uid = 1000; # pinned: referenced by the HGFS mount in modules/vmware.nix
      extraGroups = [ "networkmanager" "wheel" ];
      shell = pkgs.zsh;
      openssh.authorizedKeys.keys = [
        # TODO: paste vncs SSH public key(s) here
        # "ssh-ed25519 AAAA... vncs@host"
      ];
    };
  };
}
