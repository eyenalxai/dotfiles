{ osConfig, pkgs, ... }:

let
  palette = import ../../palette.nix;
  theme = osConfig.desktop.theme;
in
{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
      # Helium stays the browser and file-type default while Chrome is also installed.
      "application/pdf" = [ "helium.desktop" ];
      "application/rdf+xml" = [ "helium.desktop" ];
      "application/rss+xml" = [ "helium.desktop" ];
      "application/xhtml+xml" = [ "helium.desktop" ];
      "application/xhtml_xml" = [ "helium.desktop" ];
      "application/xml" = [ "helium.desktop" ];
      "image/gif" = [ "helium.desktop" ];
      "image/jpeg" = [ "helium.desktop" ];
      "image/png" = [ "helium.desktop" ];
      "image/webp" = [ "helium.desktop" ];
      "text/html" = [ "helium.desktop" ];
      "text/xml" = [ "helium.desktop" ];
      "video/matroska" = [ "org.kde.haruna.desktop" ];
      "video/x-matroska" = [ "org.kde.haruna.desktop" ];
      "x-scheme-handler/http" = [ "helium.desktop" ];
      "x-scheme-handler/https" = [ "helium.desktop" ];
    };
  };

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "ghostty -e {cmd}";
        "launch-prefix" = "uwsm app -- ";
        font = "GeistMono Nerd Font:size=12";
        width = 44;
        lines = 10;
        prompt = "> ";
        layer = "overlay";
        anchor = "center";
      };
      colors = {
        background = "${palette.base}f2";
        text = "${palette.text}ff";
        match = "${palette.blue}ff";
        selection = "${palette.surface1}ff";
        "selection-text" = "${palette.text}ff";
        "selection-match" = "${palette.lavender}ff";
        counter = "${palette.subtext}ff";
        border = "${palette.blue}ff";
      };
      border = {
        width = 2;
        radius = 10;
      };
    };
  };

  services.mako = {
    enable = true;
    settings = {
      font = "GeistMono Nerd Font 10";
      "background-color" = "#${palette.base}";
      "text-color" = "#${palette.text}";
      "border-color" = "#${palette.blue}";
      "progress-color" = "#${palette.blue}";
      "border-size" = 2;
      "border-radius" = 8;
      "padding" = 12;
      "margin" = 14;
      "width" = 360;
      "height" = 160;
      "default-timeout" = 5000;
      "anchor" = "top-right";
      "layer" = "overlay";
      "icons" = true;
      "markup" = true;
      "max-visible" = 5;
    };
  };

  gtk = {
    enable = true;
    colorScheme = "dark";
    font = {
      name = "Geist";
      size = 11;
    };
    theme = {
      name = theme.gtkTheme;
      package = theme.gtkThemePackage;
    };
    iconTheme = {
      name = theme.iconTheme;
      package = theme.iconThemePackage;
    };
    cursorTheme = {
      name = theme.cursor.name;
      package = theme.cursor.package;
      size = theme.cursor.size;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "xdgdesktopportal";
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = false;
    name = theme.cursor.name;
    package = theme.cursor.package;
    size = theme.cursor.size;
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = theme.gtkTheme;
      icon-theme = theme.iconTheme;
      cursor-theme = theme.cursor.name;
      cursor-size = theme.cursor.size;
      font-name = "Geist 11";
      monospace-font-name = "GeistMono Nerd Font 11";
      clock-format = "24h";
    };
  };

  home.sessionVariables = {
    XCURSOR_THEME = theme.cursor.name;
    XCURSOR_SIZE = toString theme.cursor.size;
  };
}
