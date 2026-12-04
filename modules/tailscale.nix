{ ... }: {
  flake.nixosModules.tailscale = {
    services.tailscale = {
      enable = true;
      openFirewall = true;
      extraSetFlags = [ "--ssh" ];
    };

    systemd.services.tailscaled.wantedBy = [ "multi-user.target" ];
  };
}
