{ ... }: {
  flake.nixosModules.network = {
    networking.hostName = "nixos";

    # NetworkManager does DHCP on whatever interface Hyper-V presents, so nothing
    # here depends on the virtual switch's subnet or on the NIC's kernel name
    # (eth0 for the hv_netvsc synthetic adapter).
    networking.networkmanager.enable = true;

    # NetworkManager owns DHCP; keep the legacy dhcpcd path out of the way.
    networking.useDHCP = false;
  };
}
