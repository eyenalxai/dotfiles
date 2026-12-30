{ config, lib, pkgs, hostName, ... }:

let
  luksDevice = "cryptroot";
  luksMapper = "/dev/mapper/${luksDevice}";
  btrfsMountpoints = [
    "/"
    "/home"
    "/nix"
    "/var"
    "/.snapshots"
  ];
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/apps/steam.nix
  ];

  assertions = [
    {
      assertion = config.boot.initrd.luks.devices ? ${luksDevice};
      message = "Generated hardware-configuration.nix must define LUKS device ${luksDevice}.";
    }
  ]
  ++ map (mountpoint: {
    assertion =
      config.fileSystems ? ${mountpoint}
      && config.fileSystems.${mountpoint} ? device
      && config.fileSystems.${mountpoint} ? fsType
      && config.fileSystems.${mountpoint}.device == luksMapper
      && config.fileSystems.${mountpoint}.fsType == "btrfs"
      && lib.any (option: lib.hasPrefix "subvol=" option) config.fileSystems.${mountpoint}.options;
    message = "Generated hardware-configuration.nix must define btrfs mountpoint ${mountpoint} on ${luksMapper}.";
  }) btrfsMountpoints;

  # Boot: preserve the existing NixOS systemd-boot setup and Windows 11 entry.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.systemd-boot.editor = false;
  boot.loader.systemd-boot.bootCounting.enable = true;
  # The verified highest firmware console mode is 1920x1080 on this host.
  boot.loader.systemd-boot.consoleMode = "max";
  boot.loader.systemd-boot.windows = {
    "11" = {
      title = "Windows 11";
      efiDeviceHandle = "HD0b";
    };
  };
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Request the largest available GOP mode for logs before amdgpu loads.
  boot.kernelParams = [ "video=efifb:auto" ];

  # Wait for early amdgpu KMS before starting the LUKS prompt.
  boot.initrd.systemd.services."systemd-cryptsetup@${luksDevice}" = {
    overrideStrategy = "asDropin";
    after = [ "systemd-modules-load.service" ];
  };

  # Hardware support.
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  hardware.cpu.amd.updateMicrocode = true;
  # Load amdgpu in the initrd so the LUKS prompt uses native KMS modes.
  hardware.amdgpu.initrd.enable = true;

  # Networking is shared in modules/system/network.nix; only the host name is set here.
  networking.hostName = hostName;

  # Steam's Linux client requires X11 or XWayland.
  programs.hyprland.xwayland.enable = true;

  # OpenCode runs as a user-managed service configured with
  # `opencode service set hostname 0.0.0.0`; opt the firewall rule in explicitly.
  my.opencode.openFirewall = true;

  # Btrfs mount options (subvol=... comes from hardware-configuration.nix).
  fileSystems = lib.genAttrs btrfsMountpoints (_: {
    options = [ "compress=zstd" "noatime" ];
  });

  system.stateVersion = "26.11";
}
