{ pkgs, ... }:
{
  imports = [
    ./podman.nix
  ];

  boot.kernelModules = [
    "wireguard"
    "nf_tables"
    "nf_nat"
    "nft_masq"
    "nft_compat"
    "ip_tables"
    "iptable_filter"
    "iptable_nat"
    "ipt_MASQUERADE"
    "ip6_tables"
    "ip6table_filter"
    "ip6table_nat"
    "nf_conntrack"
    "nf_defrag_ipv4"
    "xt_conntrack"
    "xt_addrtype"
    "xt_mark"
  ];

  boot.kernel.sysctl = {
    "net.ipv4.conf.all.src_valid_mark" = 1;
    "net.ipv6.conf.all.disable_ipv6" = 0;
    "net.ipv6.conf.default.forwarding" = 1;
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/wg-easy 0750 root root -"
  ];

  systemd.services."podman-wg-network-create" = {
    description = "create wg podman network";
    before = [ "wg-easy.service" ];
    requires = [ "podman.service" ];
    wantedBy = [ "wg-easy.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      ${pkgs.podman}/bin/podman network rm wg || true
      ${pkgs.podman}/bin/podman network create \
        --driver bridge \
        --subnet 10.42.42.0/24 \
        --subnet fdcc:ad94:bacf:61a3::/64 \
        wg || true
    '';
  };

  virtualisation.oci-containers.containers."wg-easy" = {
    image = "ghcr.io/wg-easy/wg-easy:15.4.0";
    autoStart = true;

    networks = [ "wg" ];

    ports = [
      "51820:51820/udp"
      "51821:51821/tcp"
    ];

    environment = {
      HOST = "0.0.0.0";
      PORT = "51821";
      INSECURE = "true";
    };

    labels = {
      "io.containers.autoupdate" = "registry";
    };

    extraOptions = [
      "--privileged=true"
      "--ip=10.42.42.42"
      "--ip6=fdcc:ad94:bacf:61a3::2a"
      "--cap-add=NET_ADMIN"
      "--cap-add=NET_RAW"
      "--sysctl=net.ipv4.ip_forward=1"
      "--sysctl=net.ipv4.conf.all.src_valid_mark=1"
      "--sysctl=net.ipv6.conf.all.disable_ipv6=0"
      "--sysctl=net.ipv6.conf.default.forwarding=1"
    ];

    volumes = [
      "/var/lib/wg-easy:/etc/wireguard"
    ];
  };
}
