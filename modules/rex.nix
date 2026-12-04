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
  };
}
