{ config, lib, pkgs, osConfig, ... }:

let
  wallpaper = ../assets/wallpaper.png;
  hyprctl = "${osConfig.programs.hyprland.package}/bin/hyprctl";
  loginctl = "${pkgs.systemd}/bin/loginctl";
  hyprlock = "${config.programs.hyprlock.package}/bin/hyprlock";

  hyprpolkitagent = pkgs.writeShellScriptBin "desktop-hyprpolkitagent" ''
    exec ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent "$@"
  '';

  powerMenu = pkgs.writeShellApplication {
    name = "desktop-power-menu";
    runtimeInputs = [
      pkgs.fuzzel
      pkgs.hyprlock
      pkgs.systemd
      pkgs.uwsm
    ];
    text = ''
      choice="$(printf '%s\n' Lock Logout Reboot Shutdown | fuzzel --dmenu --prompt 'Power: ')" || exit 0
      case "$choice" in
        Lock) exec hyprlock ;;
        Logout) exec uwsm stop ;;
        Reboot) exec systemctl reboot ;;
        Shutdown) exec systemctl poweroff ;;
        *) exit 0 ;;
      esac
    '';
  };

  screenshot = pkgs.writeShellApplication {
    name = "desktop-screenshot";
    runtimeInputs = [
      pkgs.grim
      pkgs.slurp
      pkgs.wl-clipboard
      pkgs.libnotify
    ];
    text = ''
      geometry="$(slurp)" || exit 0
      if [ -z "$geometry" ]; then
        exit 0
      fi
      grim -g "$geometry" - | wl-copy
      notify-send "Screenshot" "Selection copied to clipboard"
    '';
  };
in
{
  options.desktop.hyprland.host = lib.mkOption {
    default = { };
    type = lib.types.submodule {
      options = {
        monitorScale = lib.mkOption {
          type = lib.types.either lib.types.str lib.types.float;
          default = "auto";
        };
        touchpadNaturalScroll = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        touchpadScrollFactor = lib.mkOption {
          type = lib.types.float;
          default = 1.0;
        };
        touchpadClickfingerBehavior = lib.mkOption {
          type = lib.types.bool;
          default = false;
        };
        keyboardKeymap = lib.mkOption {
          type = lib.types.nullOr (lib.types.submodule {
            options = {
              device = lib.mkOption { type = lib.types.str; };
              file = lib.mkOption { type = lib.types.path; };
            };
          });
          default = null;
        };
        brightnessDevice = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
      };
    };
  };

  config = {
  home.packages = [
    hyprpolkitagent
    powerMenu
    screenshot
    pkgs.nautilus
    pkgs.telegram-desktop
  ];

  xdg.configFile."hypr/hyprland.lua".source = ../hyprland.lua;
  xdg.configFile."hypr/workspaces.lua".source = ../workspaces.lua;
  xdg.configFile."hypr/host.lua".text = "return " + lib.generators.toLua { } config.desktop.hyprland.host + "\n";

  services.swayosd = {
    enable = true;
    stylePath = ./swayosd.css;
  };

  xdg.configFile."swayosd/config.toml".text = ''
    [server]
    max_volume = 100
    show_percentage = true
  '';

  services.hyprpaper = {
    enable = true;
    settings = {
      splash = false;
      wallpaper = [
        {
          monitor = "*";
          path = "${wallpaper}";
          fit_mode = "fill";
        }
      ];
    };
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };
      background = [
        {
          path = "${wallpaper}";
          blur_passes = 3;
          blur_size = 8;
          brightness = 0.75;
        }
      ];
      input-field = [
        {
          size = "300, 50";
          position = "0, -80";
          monitor = "";
          dots_center = true;
          fade_on_empty = false;
          font_color = "rgb(205, 214, 244)";
          inner_color = "rgb(49, 49, 68)";
          outer_color = "rgb(137, 180, 250)";
          outline_thickness = 3;
          placeholder_text = "Password...";
          shadow_passes = 2;
        }
      ];
      label = [
        {
          text = osConfig.networking.hostName;
          color = "rgb(203, 166, 247)";
          font_size = 28;
          font_family = "Inter";
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = hyprlock;
        before_sleep_cmd = "${loginctl} lock-session";
        after_sleep_cmd = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        ignore_dbus_inhibit = false;
      };
      listener = [
        {
          timeout = 1800;
          on-timeout = "${loginctl} lock-session";
        }
        {
          timeout = 600;
          on-timeout = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
      ];
    };
  };

  # hyprpolkitagent is autostarted from hyprland.lua so it registers for the
  # graphical logind session (it inherits XDG_SESSION_ID from Hyprland).
  };
}
