{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    # System
    ./hardware-configuration.nix
    ../../modules/nixos/base
    # Services
    ../../modules/nixos/services/3x-ui.nix
  ];

  networking.hostName = "tuntun";
  systemd.network.networks."10-lan" = {
    matchConfig.Name = "en*";
    address = [ "10.10.10.15/23" ];
    routes = [ { Gateway = "10.10.10.1"; } ];
    dns = [ "10.10.10.245" ];
    networkConfig.MulticastDNS = true;
  };

  environment.systemPackages = with pkgs; [
    toilet
    cmatrix
  ];

  system.stateVersion = "26.05";
}
