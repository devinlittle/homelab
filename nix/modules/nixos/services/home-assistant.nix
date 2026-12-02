{ pkgs, lib, ... }: {

  systemd.tmpfiles.rules = [
    "d /var/lib/home-assistant 0750 root root -"
  ];

  services.home-assistant = {
    enable = true;
    configDir = "/var/lib/home-assistant";
    configWritable = lib.mkDefault true;
    themes = with pkgs.home-assistant-themes; [
      catppuccin
    ];
  };
}
