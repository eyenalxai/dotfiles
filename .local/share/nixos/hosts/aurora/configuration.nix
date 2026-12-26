# Aurora host configuration entrypoint. The installer-generated machine.nix
# holds filesystem identities and profile defaults; keep it unchanged across
# normal configuration changes and import it alongside the shared modules.
{
  imports = [ ./machine.nix ];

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
