{ config, pkgs, ... }:

{
  assertions = [
    {
      assertion =
        !config.programs.steam.enable
        || !config.programs.hyprland.enable
        || config.programs.hyprland.xwayland.enable;
      message = "Steam requires XWayland when Hyprland is enabled.";
    }
  ];

  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.localPackages.proton-ge ];
  };
}
