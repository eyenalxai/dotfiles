{ config, lib, pkgs, ... }:

let
  cfg = config.desktop.theme;
  reservedEnvironmentKeys = [
    "GTK_THEME"
    "XCURSOR_THEME"
    "XCURSOR_SIZE"
  ];
  waylandEnvironmentType = lib.types.addCheck (lib.types.attrsOf lib.types.str) (
    env: !(builtins.any (key: builtins.elem key reservedEnvironmentKeys) (builtins.attrNames env))
  );
in
{
  options.desktop.theme = {
    cursor = {
      name = lib.mkOption {
        type = lib.types.str;
        default = "Adwaita";
        description = "GTK and X cursor theme name.";
      };
      size = lib.mkOption {
        type = lib.types.ints.positive;
        default = 24;
        description = "GTK and X cursor size.";
      };
      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.adwaita-icon-theme;
        description = "Package providing the cursor theme.";
      };
    };
    gtkTheme = lib.mkOption {
      type = lib.types.str;
      default = "Adwaita-dark";
      description = "GTK theme name.";
    };
    gtkThemePackage = lib.mkOption {
      type = lib.types.package;
      default = pkgs.gnome-themes-extra;
      description = "Package providing the GTK theme.";
    };
    iconTheme = lib.mkOption {
      type = lib.types.str;
      default = "Adwaita";
      description = "GTK icon theme name.";
    };
    iconThemePackage = lib.mkOption {
      type = lib.types.package;
      default = pkgs.adwaita-icon-theme;
      description = "Package providing the icon theme.";
    };
    waylandEnvironment = lib.mkOption {
      type = waylandEnvironmentType;
      default = {
        QT_QPA_PLATFORM = "wayland";
        QT_QPA_PLATFORMTHEME = "xdgdesktopportal";
        GDK_BACKEND = "wayland";
        NIXOS_OZONE_WL = "1";
        MOZ_ENABLE_WAYLAND = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
      };
      description = "Wayland environment variables shared by NixOS, Home Manager, and Hyprland; may not shadow GTK_THEME or cursor keys.";
    };
    sessionVariables = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        GTK_THEME = config.desktop.theme.gtkTheme;
        XCURSOR_THEME = config.desktop.theme.cursor.name;
        XCURSOR_SIZE = toString config.desktop.theme.cursor.size;
      }
      // config.desktop.theme.waylandEnvironment;
      readOnly = true;
      description = "Combined desktop environment variables derived from the theme options.";
    };
  };

  config = {
    environment.sessionVariables = cfg.sessionVariables;

    environment.systemPackages = [
      cfg.cursor.package
      cfg.gtkThemePackage
      cfg.iconThemePackage
    ];
  };
}
