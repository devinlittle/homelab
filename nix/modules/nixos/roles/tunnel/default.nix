{ }: {
  imports = [
    ../../services/3x-ui.nix
    ../../services/wg-easy.nix
  ];

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;
  boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = 1;
}
