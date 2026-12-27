{ pkgs, ... }:

{
  # Fonts and dark theme defaults.
  fonts.packages = with pkgs; [
    localPackages.geist-font
    localPackages.geist-mono-nerdfont
    localPackages.tinos
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
  ];
  fonts.fontconfig.defaultFonts = {
    sansSerif = [
      "Geist"
      "Noto Sans"
    ];
    serif = [
      "Tinos"
      "Noto Serif"
    ];
    monospace = [
      "GeistMono Nerd Font"
      "Geist Mono"
      "Noto Sans Mono"
    ];
    emoji = [ "Noto Color Emoji" ];
  };
  fonts.fontconfig.aliases = {
    "Geist Sans" = {
      prefer = [ "Geist" ];
    };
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
