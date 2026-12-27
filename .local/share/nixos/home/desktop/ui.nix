{ pkgs, ... }:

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
        background = "1e1e2ef2";
        text = "cdd6f4ff";
        match = "89b4faff";
        selection = "45475aff";
        "selection-text" = "cdd6f4ff";
        "selection-match" = "b4befeff";
        counter = "a6adc8ff";
        border = "89b4faff";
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
      "background-color" = "#1e1e2e";
      "text-color" = "#cdd6f4";
      "border-color" = "#89b4fa";
      "progress-color" = "#89b4fa";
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
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    cursorTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size = 24;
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
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Adwaita-dark";
      icon-theme = "Adwaita";
      cursor-theme = "Adwaita";
      cursor-size = 24;
      font-name = "Geist 11";
      monospace-font-name = "GeistMono Nerd Font 11";
      clock-format = "24h";
    };
  };

  home.sessionVariables = {
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
  };
}
