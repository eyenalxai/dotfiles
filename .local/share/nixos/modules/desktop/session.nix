{ config, lib, pkgs, ... }:

{
  # Shared Hyprland/UWSM session and greetd autologin for box and mac.
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    # Box enables XWayland for Steam in its host configuration.
    xwayland.enable = lib.mkDefault false;
  };

  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      initial_session = {
        command = "${pkgs.uwsm}/bin/uwsm start -e -D Hyprland hyprland.desktop";
        user = config.my.user.name;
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

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };

  # System-level desktop utilities not owned by home-manager.
  environment.systemPackages = with pkgs; [
    grim
    slurp
    wl-clipboard
    playerctl
    libnotify
    pwvucontrol
  ];
}
