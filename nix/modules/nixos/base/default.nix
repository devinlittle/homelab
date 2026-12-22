{
  inputs,
  lib,
  config,
  pkgs,
  ...
}:
{
  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";

  networking.hostName = lib.mkDefault "";
  networking.useNetworkd = true;
  systemd.network.enable = true;
  networking.useDHCP = false;
  networking.dhcpcd.enable = false;
  networking.firewall.enable = false;

  systemd.network.networks."10-lan" = lib.mkDefault {
    matchConfig.Name = "en* eth*";
    networkConfig = {
      DHCP = "yes";
      IPv6AcceptRA = true;
      MulticastDNS = true;
    };
    dhcpV4Config.SendHostname = true;
  };
  services.resolved.enable = lib.mkDefault true;
  services.resolved.settings.Resolve.MulticastDNS = lib.mkDefault "yes";

  environment.systemPackages = with pkgs; [
    fastfetch
    vim
    git
    curl
    tmux
    btop
    iperf3
    bind.dnsutils
    xfsprogs
  ];

  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops = {
    defaultSopsFile = ../../../secrets/secrets.yaml;
  };

  services.kanidm = {
    enable = true;

    client = {
      enable = true;
      settings.uri = "https://auth.home.devinlittle.net";
    };

    unix = {
      enable = true;
      sshIntegration = true;
      settings = {
        version = "2";
        kanidm = {
          pam_allowed_login_groups = [ "homelab_admins" ];

          map_group = [
            {
              local = "wheel";
              "with" = "homelab_admins";
            }
          ];
        };
      };
    };
  };

  users.users.root = {
    initialPassword = "root";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAd9VYvW87VL9rQpJBH+nETFHYKFt/tkcsO48N6vasNS openpgp:0xC4CC9852"
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # TODO: handle this for raspberrypi hosts?
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  hardware.enableRedistributableFirmware = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    max-jobs = "auto";
    cores = 0;
    http-connections = 50;
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "devin"
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  documentation = {
    nixos.enable = false;
    man.cache.enable = false;
    doc.enable = false;
  };
}
