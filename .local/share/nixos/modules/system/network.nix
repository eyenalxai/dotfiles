{ ... }:

{
  # Shared networking: systemd-networkd + iwd + systemd-resolved, no
  # NetworkManager and no wpa_supplicant. Interface names are not hardcoded;
  # the units match by link type so wlan0/wld0 and enp4s0 both work.
  networking.networkmanager.enable = false;
  networking.wireless.enable = false;
  networking.wireless.iwd.enable = true;
  networking.useNetworkd = true;
  networking.useDHCP = false;
  services.resolved.enable = true;
  systemd.network.wait-online.anyInterface = true;

  # Prevent ARP flux when Ethernet and Wi-Fi share a subnet: each interface
  # answers only for its own IPs and announces its own source address.
  boot.kernel.sysctl = {
    "net.ipv4.conf.all.arp_ignore" = 1;
    "net.ipv4.conf.all.arp_announce" = 2;
  };

  systemd.network.networks."10-ethernet" = {
    matchConfig.Type = "ether";
    networkConfig.DHCP = "ipv4";
    dhcpV4Config.RouteMetric = 100;
    ipv6AcceptRAConfig.RouteMetric = 100;
  };

  systemd.network.networks."20-wlan" = {
    matchConfig.Type = "wlan";
    networkConfig.DHCP = "ipv4";
    dhcpV4Config.RouteMetric = 600;
    ipv6AcceptRAConfig.RouteMetric = 600;
  };
}
