{ ... }: {
  flake.nixosModules.vmware = { config, ... }: {
    # open-vm-tools: time sync, clean shutdown from the host, and the
    # vmhgfs-fuse client for shared folders. Headless: no X11 helpers.
    virtualisation.vmware.guest = {
      enable = true;
      headless = true;
    };

    # Windows host shared folder "Shared" (VM Settings > Options > Shared Folders).
    # Automounted on first access so boot doesn't block if sharing is disabled.
    # Owned by vncs, group-writable by `users` so the other accounts can use it too.
    fileSystems."/mnt/shared" = {
      device = ".host:/Shared";
      fsType = "fuse./run/current-system/sw/bin/vmhgfs-fuse";
      options = [
        "allow_other"
        "auto_unmount"
        "uid=${toString config.users.users.vncs.uid}"
        "gid=${toString config.users.groups.users.gid}"
        "umask=0002"
        "nofail"
        "x-systemd.automount"
        "x-systemd.device-timeout=10s"
      ];
    };
  };
}
