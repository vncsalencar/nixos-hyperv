{ ... }: {
  flake.nixosModules.tailscale = {
    services.tailscale = {
      enable = true;
      openFirewall = true;
    };

    systemd.services.tailscaled.wantedBy = [ "multi-user.target" ];
  };
}
