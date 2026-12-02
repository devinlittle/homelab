{ lib, ... }:
{
  services.matterjs-server = {
    enable = true;
    bluetoothSupport = lib.mkDefault false;
  };

}
