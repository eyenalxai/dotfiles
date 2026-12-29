# Aurora host configuration entrypoint. The installer-generated machine.nix
# holds filesystem identities and profile defaults; keep it unchanged across
# normal configuration changes and import it alongside the shared modules.
{
  imports = [ ./machine.nix ];

  # Bootloader: GRUB via Aurora's pinned defaults, recorded explicitly.
  boot.loader.grub.enable = true;
  boot.loader.systemd-boot.enable = false;
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.efiInstallAsRemovable = true;
  boot.loader.grub.device = "nodev";
  boot.loader.grub.configurationLimit = 100;
  boot.loader.grub.default = "0";
  boot.loader.grub.timeoutStyle = "hidden";
  boot.loader.timeout = 1;
  boot.loader.grub.font = null;
  boot.loader.grub.splashImage = null;
  boot.loader.grub.theme = null;
  boot.loader.grub.useOSProber = false;
  boot.loader.grub.gfxmodeEfi = "auto";
  boot.loader.grub.gfxpayloadEfi = "keep";
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.efi.efiSysMountPoint = "/boot/efi";

  networking.hostName = "aurora";
  aurora.firstboot.passwordHooks = false;

  # OpenSSH starts at boot through Aurora's declarative option; key-only auth
  # and the authorized SSH Personal key come from the shared NixOS module.
  aurora.openssh.startAtBoot = true;

  # Aurora updates read and write this flake at its home-directory path.
  aurora.update.flake = "/home/gec/.local/share/nixos#aurora";

  # Non-shared desktop extras are explicitly disabled while the required
  # Apple hardware support stays inherited from the Aurora modules:
  # hardware.asahi, the linux-aurora kernel, SEP/Touch ID/fprintd, firstboot
  # and installed Stage 1 payloads, power/lid/sleep defaults, and display,
  # audio, keyboard, trackpad, and wireless hardware support.
  aurora.flatpak.enable = false;
  services.flatpak.enable = false;
  aurora.fexMesa.enable = false;
  aurora.btsync.enable = false;
  aurora.wifiFirmware.followMacOS = false;
  aurora.wifisync.enable = false;
  environment.etc."NetworkManager/conf.d/80-aurora-neo-mt7932.conf".enable = false;

  users.users."gec" = {
    isNormalUser = true;
    extraGroups = [ "wheel" "video" "render" "audio" "input" "bluetooth" ];
  };
}
