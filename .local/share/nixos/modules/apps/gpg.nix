{ pkgs, ... }:

{
  programs.gnupg.agent = {
    enable = true;
    # pinentry-gnome3 is built with libsecret: passphrases can be saved to the
    # unlocked default keyring (pinentry external-cache protocol).
    pinentryPackage = pkgs.pinentry-gnome3;
  };
}
