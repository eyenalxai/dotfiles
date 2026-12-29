{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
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
  # Request the largest available GOP mode for logs before amdgpu loads.
  boot.kernelParams = [ "video=efifb:auto" ];

  # Wait for early amdgpu KMS before starting the LUKS prompt.
  boot.initrd.systemd.services."systemd-cryptsetup@cryptroot" = {
    overrideStrategy = "asDropin";
    after = [ "systemd-modules-load.service" ];
  };

  # Hardware support.
  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  hardware.cpu.amd.updateMicrocode = true;
  # Load amdgpu in the initrd so the LUKS prompt uses native KMS modes.
  hardware.amdgpu.initrd.enable = true;

  # Rootless container runtime for local development.
  virtualisation.podman = {
    enable = true;
    extraPackages = [ pkgs.podman-compose ];
  };
  virtualisation.containers.registries.settings = {
    "unqualified-search-registries" = [ "docker.io" ];
  };

  # Networking is shared in modules/system/network.nix; only the host name is set here.
  networking.hostName = "liuchu";

  # OpenCode managed service listens on all interfaces after `opencode service set
  # hostname 0.0.0.0`. Open its default TCP port generically so no LAN interface
  # names or addresses are committed.
  networking.firewall.allowedTCPPorts = [ 49374 ];

  # Btrfs mount options (subvol=... comes from hardware-configuration.nix).
  fileSystems."/".options = [ "compress=zstd" "noatime" ];
  fileSystems."/home".options = [ "compress=zstd" "noatime" ];
  fileSystems."/nix".options = [ "compress=zstd" "noatime" ];
  fileSystems."/var".options = [ "compress=zstd" "noatime" ];
  fileSystems."/.snapshots".options = [ "compress=zstd" "noatime" ];

  # User: password remains managed by the existing shadow database; Bluetooth
  # services and the Adwaita Bluetooth manager are shared in modules/desktop.nix.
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
}
