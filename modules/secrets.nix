{ ... }: {
  flake.nixosModules.secrets = { config, lib, pkgs, ... }: let
    users = lib.filter (u: u.isNormalUser) (lib.attrValues config.users.users);
  in {
    # Secret Service (what shokai and other keyring clients use) without a
    # desktop: secrets live in each user's pass store, unlocked by gpg-agent.
    services.passSecretService.enable = true;

    programs.gnupg.agent = {
      enable = true;
      # passphrase prompt in the terminal, so it works over SSH
      pinentryPackage = pkgs.pinentry-curses;
      settings = {
        default-cache-ttl = 28800;
        max-cache-ttl = 28800;
      };
    };

    # pass-secret-service has no terminal of its own, so gpg-agent prompts
    # on the one it last saw: point it at each new shell
    environment.interactiveShellInit = ''
      ${pkgs.gnupg}/bin/gpg-connect-agent --quiet updatestartuptty /bye >/dev/null 2>&1
    '';

    environment.systemPackages = [ pkgs.pass ];

    # The pass store needs a GPG key, which can't be declared here: on every
    # rebuild, say who still has to set one up and how
    system.activationScripts.passStoreCheck.text = lib.concatMapStrings (u: ''
      if [ ! -f ${lib.escapeShellArg "${u.home}/.password-store/.gpg-id"} ]; then
        echo "secrets: ${u.name} has no pass store yet, so saved passwords won't work. As ${u.name}, run once:" >&2
        echo '  gpg --quick-gen-key "Your Name <you@example.com>"' >&2
        echo '  pass init you@example.com' >&2
      fi
    '') users;
  };
}
