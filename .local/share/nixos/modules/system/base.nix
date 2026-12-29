{ lib, ... }:

{
  nix.settings.experimental-features = lib.mkDefault [ "nix-command" "flakes" ];
  nix.settings.trusted-users = lib.mkForce [ "root" "@wheel" ];
  nix.settings.http-connections = 25;
  nix.channel.enable = false;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Wipe /tmp contents on every boot so scratch files never persist across reboots.
  boot.tmp.cleanOnBoot = true;

  # Fallback swap matches the workstation; Aurora's minimal profile omits zram.
  zramSwap.enable = true;
  services.btrfs.autoScrub.enable = true;

  time.timeZone = "Europe/Samara";
  i18n.defaultLocale = "en_US.UTF-8";
}
