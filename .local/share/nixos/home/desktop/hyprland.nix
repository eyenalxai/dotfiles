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
    runtimeInputs = [ pkgs.grimblast ];
    text = ''
      exec grimblast --notify copysave area
    '';
  };

  palette = import ../../palette.nix;

  toRgb =
    hex:
    let
      channel = i: (builtins.fromTOML "x = 0x${builtins.substring (i * 2) 2 hex}").x;
    in
    "rgb(${toString (channel 0)}, ${toString (channel 1)}, ${toString (channel 2)})";

  hostLua = config.desktop.hyprland.host // {
    env = {
      XCURSOR_THEME = osConfig.desktop.theme.cursor.name;
      XCURSOR_SIZE = toString osConfig.desktop.theme.cursor.size;
      GTK_THEME = osConfig.desktop.theme.gtkTheme;
    }
    // osConfig.desktop.theme.waylandEnvironment;
    workspaces = {
      slots = config.desktop.workspaces.slots;
      visibleSlots = config.desktop.workspaces.visibleSlots;
      stateDirName = config.desktop.workspaces.stateDirName;
      stateFileName = config.desktop.workspaces.stateFileName;
      mergedFileName = config.desktop.workspaces.mergedFileName;
    };
  };

  swayosdStyle = pkgs.writeText "swayosd.css" ''
    window#osd {
      border-radius: 10px;
      border: 2px solid #${palette.blue};
      background: #${palette.base}f5;
    }

    window#osd #container {
      margin: 14px 18px;
    }

    window#osd image,
    window#osd label {
      color: #${palette.text};
    }

    window#osd label {
      font-family: "Geist";
      font-size: 13px;
      font-weight: 600;
    }

    window#osd progressbar:disabled,
    window#osd image:disabled {
      opacity: 0.5;
    }

    window#osd progressbar,
    window#osd segmentedprogress {
      min-height: 6px;
      border-radius: 999px;
      background: transparent;
      border: none;
    }

    window#osd trough,
    window#osd segment {
      min-height: inherit;
      border-radius: inherit;
      border: none;
      background: #${palette.surface1};
    }

    window#osd progress,
    window#osd segment.active {
      min-height: inherit;
      border-radius: inherit;
      border: none;
      background: #${palette.blue};
    }

    window#osd segment {
      margin-left: 8px;
    }

    window#osd segment:first-child {
      margin-left: 0;
    }
  '';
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
        touchpadTapToClick = lib.mkOption {
          type = lib.types.bool;
          default = true;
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
    pkgs.localPackages.desktop-volume
    pkgs.nautilus
    pkgs.telegram-desktop
  ];

  xdg.configFile."hypr/hyprland.lua".source = ../hyprland.lua;
  xdg.configFile."hypr/workspaces.lua".source = ../workspaces.lua;
  xdg.configFile."hypr/host.lua".text = "return " + lib.generators.toLua { } hostLua + "\n";
  xdg.configFile."hypr/palette.lua".text = "return " + lib.generators.toLua { } palette + "\n";

  services.swayosd = {
    enable = true;
    stylePath = swayosdStyle;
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
          font_color = toRgb palette.text;
          font_family = "Geist";
          inner_color = toRgb palette.surface0;
          outer_color = toRgb palette.blue;
          outline_thickness = 3;
          placeholder_text = "Password...";
          shadow_passes = 2;
        }
      ];
      label = [
        {
          text = osConfig.networking.hostName;
          color = toRgb palette.mauve;
          font_size = 28;
          font_family = "Geist";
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
