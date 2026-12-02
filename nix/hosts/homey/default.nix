{
  imports = [
    # System
    ./hardware-configuration.nix
    # Smart Home Role
    ../../modules/nixos/roles/home-assistant
  ];

  networking.hostName = "homey";
  systemd.network.networks."10-lan" = {
    matchConfig.Name = "en*";
    address = [ "10.10.10.25/23" ];
    routes = [ { Gateway = "10.10.10.1"; } ];
    dns = [ "10.10.10.245" ];
    networkConfig.MulticastDNS = true;
  };

  system.stateVersion = "26.11";
}
