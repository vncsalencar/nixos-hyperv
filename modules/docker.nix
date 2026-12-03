{ ... }: {
  flake.nixosModules.docker = { pkgs, ... }: {
    virtualisation.docker.enable = true;

    # provides the `docker compose` subcommand as a CLI plugin
    environment.systemPackages = [ pkgs.docker-compose ];

    # docker group membership is root-equivalent; vncs is already in wheel
    users.users.vncs.extraGroups = [ "docker" ];
  };
}
