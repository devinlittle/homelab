{
  imports = [
    ./podman.nix
  ];

  systemd.tmpfiles.rules = [
    "d /var/lib/3x-ui/db 0750 root root -"
    "d /var/lib/3x-ui/cert 0750 root root -"
  ];

  virtualisation.oci-containers.containers."3x-ui" = {
    image = "ghcr.io/mhsanaei/3x-ui:v3.11.0";
    autoStart = true;
    extraOptions = [
      "--network=host"
    ];
    volumes = [
      "/var/lib/3x-ui/db:/etc/x-ui"
      "/var/lib/3x-ui/cert:/root/cert"
    ];
    environment = {
      XRAY_VMESS_AEAD_FORCED = "false";
    };
  };
}
