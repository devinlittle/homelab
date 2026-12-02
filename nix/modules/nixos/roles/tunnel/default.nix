{
  imports = [
    ../../services/3x-ui.nix
    ../../services/wg-easy.nix
  ];

  boot.kernel.sysctl = {
    "net.core.rmem_default" = 4194304;
    "net.core.wmem_default" = 4194304;
    "net.core.rmem_max" = 67108864;
    "net.core.wmem_max" = 67108864;
    "net.core.netdev_max_backlog" = 32768;
    "net.ipv4.udp_rmem_min" = 16384;
    "net.ipv4.udp_wmem_min" = 16384;

    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };
}
