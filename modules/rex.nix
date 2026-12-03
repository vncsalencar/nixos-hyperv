# Rex (https://www.superlogical.com/rex/docs/linux/installation), run as a
# login server: one root process that maps each caller to an OS account and
# starts a Rex server as that account. Mirrors modules/nixos/services/rex.nix
# in the bare-metal repo.
#
# Every account is reached through the same Tailscale login, so each normal
# user is granted to that one principal and `defaults` lands it on vncs. Pick
# another account by putting it in the address: `rex -S <user>@<tailnet-name>`.
{ inputs, ... }: let
  principal = "tailscale:viniciusale4@gmail.com";
in {
  flake.nixosModules.rex = { config, lib, ... }: {
    imports = [ inputs.rex.nixosModules.default ];

    services.rex.loginServer = {
      enable = true;
      accounts = lib.mapAttrs (_: _: { principals = [ principal ]; }) (
        lib.filterAttrs (_: u: u.isNormalUser) config.users.users
      );
      defaults.${principal} = "vncs";
      # Needs the host logged in to Tailscale with HTTPS enabled for the tailnet.
      tailscaleServe.enable = true;
    };

    # Until Rex's first release the flake tarball sits behind a token. This host
    # runs stock Nix (not Determinate), so the token goes in a netrc file that
    # nix.conf points at. It is created by hand, outside the store:
    #   machine pkgs.superlogical.com login rex password <TOKEN>
    nix.settings.netrc-file = "/etc/nix/rex.netrc";

    # On every rebuild, say how to add the token when it's missing
    system.activationScripts.rexNetrcCheck.text = ''
      if ! grep -qE '^[[:space:]]*machine[[:space:]]+pkgs\.superlogical\.com([[:space:]].*)?[[:space:]]password[[:space:]]+[^<[:space:]]' /etc/nix/rex.netrc 2>/dev/null; then
        echo "rex: no token for pkgs.superlogical.com in /etc/nix/rex.netrc. Add it with:" >&2
        echo "  echo 'machine pkgs.superlogical.com login rex password <TOKEN>' | sudo tee /etc/nix/rex.netrc >/dev/null" >&2
        echo "  sudo chmod 600 /etc/nix/rex.netrc" >&2
      fi
    '';
  };
}
