{ config, lib, pkgs, ... }:

let
  opencode = pkgs.callPackage ../../pkgs/opencode { };
  opencode-desktop = pkgs.callPackage ../../pkgs/opencode-desktop { inherit opencode; };
in

{
  imports = [
    ./hardware-configuration.nix
    ./happ-desktop.nix
  ];

  # Boot: preserve the existing NixOS systemd-boot setup and Windows 11 entry.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.systemd-boot.editor = false;
  boot.loader.systemd-boot.bootCounting.enable = true;
  boot.loader.systemd-boot.windows = {
    "11" = {
      title = "Windows 11";
      efiDeviceHandle = "HD0b";
    };
  };
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Hardware support.
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Networking: systemd-networkd + systemd-resolved + iwd, no Wi-Fi GUI.
  networking.hostName = "liuchu";
  networking.useNetworkd = true;
  networking.useDHCP = false;
  services.resolved.enable = true;
  systemd.network.wait-online.anyInterface = true;

  systemd.network.networks."10-enp4s0" = {
    matchConfig.Name = "enp4s0";
    networkConfig.DHCP = "ipv4";
    dhcpV4Config.RouteMetric = 100;
    ipv6AcceptRAConfig.RouteMetric = 100;
  };

  systemd.network.networks."20-wlan0" = {
    matchConfig.Type = "wlan";
    networkConfig.DHCP = "ipv4";
    dhcpV4Config.RouteMetric = 600;
    ipv6AcceptRAConfig.RouteMetric = 600;
  };

  networking.wireless.iwd.enable = true;

  # Bluetooth and its user-session helper.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.adw-bluetooth.enable = true;

  # The user daemon can start before bluetoothd is ready during activation.
  systemd.user.services.adw-bluetooth-daemon = {
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "2s";
    };
  };

  # Btrfs mount options (subvol=... comes from hardware-configuration.nix).
  fileSystems."/".options = [ "compress=zstd" "noatime" ];
  fileSystems."/home".options = [ "compress=zstd" "noatime" ];
  fileSystems."/nix".options = [ "compress=zstd" "noatime" ];
  fileSystems."/var".options = [ "compress=zstd" "noatime" ];
  fileSystems."/.snapshots".options = [ "compress=zstd" "noatime" ];

  # User: password remains managed by the existing shadow database.
  users.groups.bluetooth = { };
  users.users.gec = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "video"
      "render"
      "audio"
      "input"
      "bluetooth"
    ];
  };

  system.stateVersion = "26.11";

  zramSwap.enable = true;
  services.btrfs.autoScrub.enable = true;

  # Runtime-downloaded CEF browser and Office preview engines used by
  # OpenCode Desktop need the FHS loader from nix-ld.
  programs.nix-ld = {
    enable = true;
    libraries = opencode-desktop.passthru.nixLdLibraries;
  };

  # 1Password runs in liuchu's graphical session and owns the SSH agent socket.
  environment.sessionVariables.SSH_AUTH_SOCK = "/home/gec/.1password/agent.sock";

  # Unfree allowlist: only the named proprietary packages.
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "1password"
    "happ-desktop"
  ];

  # Desktop applications hosted on liuchu.
  programs.gnupg.agent = {
    enable = true;
    # pinentry-gnome3 is built with libsecret: passphrases can be saved to the
    # unlocked default keyring (pinentry external-cache protocol).
    pinentryPackage = pkgs.pinentry-gnome3;
  };
  programs.amnezia-vpn = {
    enable = true;
    # Local copy of the nixpkgs recipe with the AGW public keys stripped of
    # their trailing newline; the nixpkgs build times out on API requests (1103).
    package = pkgs.callPackage ../../pkgs/amnezia-vpn { };
  };
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "gec" ];
    # Browser binary names allowed to connect to 1Password (writes
    # /etc/1password/custom_allowed_browsers, see 1Password docs).
    customAllowedBrowsers = [ "helium" ];
  };
  programs.happ.enable = true;

  # Liuchu-specific system desktop utility not owned by home-manager.
  environment.systemPackages = with pkgs; [
    pwvucontrol
  ];
}
