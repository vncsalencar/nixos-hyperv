{ ... }: {
  flake.nixosModules.network = {
    networking.hostName = "nixos";

    # NetworkManager does DHCP on whatever interface VMware presents, so nothing
    # here depends on the NAT subnet or on the NIC's kernel name (ens33/ens160).
    networking.networkmanager.enable = true;

    # NetworkManager owns DHCP; keep the legacy dhcpcd path out of the way.
    networking.useDHCP = false;
  };
}
