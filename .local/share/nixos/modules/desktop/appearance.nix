{ pkgs, ... }:

{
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

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    gnome-themes-extra
  ];
}
