{ ... }:

{
  xdg.portal = {
    enable = true;
    config = {
      common.default = [
        "hyprland"
        "gtk"
      ];
      # Hyprland reads hyprland-portals.conf first; route the Secret portal to
      # gnome-keyring so org.freedesktop.portal.Secret is available.
      hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      };
    };
  };

  # System keyring: GNOME Keyring Secret Service. greetd autologin has no PAM
  # password to unlock a password-protected keyring, so the default keyring is
  # created passwordless by home-manager activation.
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;
}
