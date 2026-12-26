{ config, lib, pkgs, ... }:

{
  # Shared Hyprland/UWSM session and greetd autologin for liuchu and aurora.
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = false;
  };

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        command = "${pkgs.uwsm}/bin/uwsm start -e -D Hyprland hyprland.desktop";
        user = "gec";
      };
      default_session = {
        command = "${pkgs.greetd}/bin/agreety --cmd ${pkgs.bash}/bin/bash";
        user = "greeter";
      };
    };
  };

  # Lock screen PAM service (hyprlock runs in the user session via home-manager).
  security.pam.services.hyprlock = { };

  # Desktop integration.
  security.polkit.enable = true;
  security.polkit.enablePkexecWrapper = true;
  programs.dconf.enable = true;
  gtk.iconCache.enable = true;

  # Audio and realtime scheduling for the desktop session.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Bluetooth and the Adwaita Bluetooth manager on both hosts.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  users.groups.bluetooth = { };
  services.adw-bluetooth.enable = true;
  # The user daemon can start before bluetoothd is ready during activation.
  systemd.user.services.adw-bluetooth-daemon = {
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "2s";
    };
  };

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

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };

  # Fonts and dark theme defaults.
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    inter
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
  ];
  fonts.fontconfig.defaultFonts = {
    sansSerif = [
      "Inter"
      "Noto Sans"
    ];
    monospace = [
      "JetBrainsMono Nerd Font"
      "JetBrains Mono"
      "Noto Sans Mono"
    ];
    emoji = [ "Noto Color Emoji" ];
  };

  environment.sessionVariables = {
    GTK_THEME = "Adwaita-dark";
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  # System-level desktop utilities not owned by home-manager.
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    gnome-themes-extra
    grim
    slurp
    wl-clipboard
    playerctl
    libnotify
    pwvucontrol
  ];
}
