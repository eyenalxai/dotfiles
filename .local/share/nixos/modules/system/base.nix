{ lib, ... }:

{
  nix.settings.experimental-features = lib.mkDefault [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  time.timeZone = "Europe/Samara";
  i18n.defaultLocale = "en_US.UTF-8";
}
