{
  imports = [
    # System
    ./hardware-configuration.nix
    ../../modules/nixos/base
    # Tunnel Role
    ../../modules/nixos/roles/tunnel
  ];

  networking.hostName = "tuntun";
  systemd.network.networks."10-lan" = {
    matchConfig.Name = "en*";
    address = [ "10.10.10.15/23" ];
    routes = [ { Gateway = "10.10.10.1"; } ];
    dns = [ "10.10.10.245" ];
    networkConfig.MulticastDNS = true;
  };

  system.stateVersion = "26.11";
}
