{ pkgs, ... }:

{
  programs.quickshell = {
    enable = true;
    configs."desktop" = ../quickshell;
    activeConfig = "desktop";
    systemd.enable = true;
    systemd.target = "graphical-session.target";
  };

  # Stop Quickshell with the graphical session so logout cannot turn a
  # missing WAYLAND_DISPLAY into a failed restart loop.
  systemd.user.services.quickshell.Unit.PartOf = [ "graphical-session.target" ];
}
