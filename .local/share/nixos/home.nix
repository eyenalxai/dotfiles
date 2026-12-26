{ config, lib, pkgs, osConfig, iyakkiSrc, ... }:

let
  wallpaper = ./assets/wallpaper.png;
  hyprctl = "${osConfig.programs.hyprland.package}/bin/hyprctl";
  loginctl = "${pkgs.systemd}/bin/loginctl";
  hyprlock = "${config.programs.hyprlock.package}/bin/hyprlock";

  hex = pkgs.callPackage ./pkgs/hex { };
  procheiro = pkgs.callPackage ./pkgs/procheiro { };
  iyakki = pkgs.callPackage ./pkgs/iyakki { inherit iyakkiSrc; };
  bun = pkgs.callPackage ./pkgs/bun { };
  rata = pkgs.callPackage ./pkgs/rata { inherit bun; };
  opencode = pkgs.callPackage ./pkgs/opencode { };
  opencode-desktop = pkgs.callPackage ./pkgs/opencode-desktop { inherit opencode; };

  hexWait = pkgs.writeShellApplication {
    name = "hex-wait-for-session";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      for _ in {1..30}; do
        if [ -n "''${WAYLAND_DISPLAY:-}" ]; then
          case "$WAYLAND_DISPLAY" in
            /*) socket="$WAYLAND_DISPLAY" ;;
            *) socket="''${XDG_RUNTIME_DIR:-/nonexistent}/$WAYLAND_DISPLAY" ;;
          esac
          if [ -S "$socket" ]; then
            exit 0
          fi
        fi
        sleep 1
      done
      echo "Hex: no ready Wayland session" >&2
      exit 1
    '';
  };

  blood019 = pkgs.writeShellScriptBin "blood-0.0.19" ''
    exec ${pkgs.blood_0_0_19}/bin/blood "$@"
  '';

  bloodDev019 = pkgs.writeShellScriptBin "blood-dev-0.0.19" ''
    exec ${pkgs.blood_0_0_19}/bin/blood-dev "$@"
  '';

  hyprpolkitagent = pkgs.writeShellScriptBin "liuchu-hyprpolkitagent" ''
    exec ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent "$@"
  '';

  powerMenu = pkgs.writeShellApplication {
    name = "liuchu-power-menu";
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
    name = "liuchu-screenshot";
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
  home.username = "gec";
  home.homeDirectory = "/home/gec";
  home.stateVersion = "26.11";

  home.packages = [
    hyprpolkitagent
    powerMenu
    screenshot
    opencode-desktop
    bun
    rata
    pkgs.telegram-desktop
    (pkgs.callPackage ./pkgs/helium-browser { })
    pkgs.yadm
    pkgs.git
    pkgs.gnupg
    pkgs.libsecret
    pkgs.nautilus
    pkgs.blood
    pkgs.blood.lld
    blood019
    bloodDev019
    hex
    procheiro
    iyakki
    pkgs.gh
  ];

  # Passwordless default keyring so the Secret Service is unlocked
  # automatically under greetd autologin.
  home.activation.liuchuDefaultKeyring = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    keyring_dir="$HOME/.local/share/keyrings"
    if [ ! -f "$keyring_dir/Default_keyring.keyring" ]; then
      mkdir -p "$keyring_dir"
      chmod 700 "$keyring_dir"
      cat > "$keyring_dir/Default_keyring.keyring" <<EOF
[keyring]
display-name=Default keyring
ctime=$(date +%s)
mtime=0
lock-on-idle=false
lock-after=false
EOF
      chmod 600 "$keyring_dir/Default_keyring.keyring"
    fi
    if [ ! -f "$keyring_dir/default" ]; then
      printf 'Default_keyring\n' > "$keyring_dir/default"
      chmod 644 "$keyring_dir/default"
    fi
  '';

  xdg.mimeApps = {
    enable = true;
    defaultApplications."inode/directory" = [ "org.gnome.Nautilus.desktop" ];
  };

  xdg.enable = true;
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
  xdg.configFile."hypr/hyprland.lua".source = ./hyprland.lua;
  xdg.configFile."hypr/workspaces.lua".source = ./workspaces.lua;

  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  programs.ghostty = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      theme = "catppuccin-mocha";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 11;
      window-padding-x = 12;
      window-padding-y = 10;
      cursor-style = "block";
      mouse-hide-while-typing = true;
      confirm-close-surface = false;
      copy-on-select = "clipboard";
    };
    themes.catppuccin-mocha = {
      palette = [
        "0=#45475a"
        "1=#f38ba8"
        "2=#a6e3a1"
        "3=#f9e2af"
        "4=#89b4fa"
        "5=#f5c2e7"
        "6=#94e2d5"
        "7=#bac2de"
        "8=#585b70"
        "9=#f38ba8"
        "10=#a6e3a1"
        "11=#f9e2af"
        "12=#89b4fa"
        "13=#f5c2e7"
        "14=#94e2d5"
        "15=#a6adc8"
      ];
      background = "1e1e2e";
      foreground = "cdd6f4";
      cursor-color = "f5e0dc";
      selection-background = "353749";
      selection-foreground = "cdd6f4";
    };
  };

  programs.quickshell = {
    enable = true;
    configs."liuchu" = ./quickshell;
    activeConfig = "liuchu";
    systemd.enable = true;
    systemd.target = "graphical-session.target";
  };

  # Stop Quickshell with the graphical session so logout cannot turn a
  # missing WAYLAND_DISPLAY into a failed restart loop.
  systemd.user.services.quickshell.Unit.PartOf = [ "graphical-session.target" ];

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        terminal = "ghostty -e {cmd}";
        "launch-prefix" = "uwsm app -- ";
        font = "JetBrainsMono Nerd Font:size=12";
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
      font = "JetBrainsMono Nerd Font 10";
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
          text = "liuchu";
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

  gtk = {
    enable = true;
    colorScheme = "dark";
    font = {
      name = "Inter";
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

  systemd.user.services.hex = {
    Unit = {
      Description = "Hex local voice dictation";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "notify";
      NotifyAccess = "main";
      ExecStartPre = "${hexWait}/bin/hex-wait-for-session";
      ExecStart = "${hex}/bin/hex service";
      Environment = [ "HEX_APPLICATION_SUPPORT_DIR=${config.xdg.dataHome}/hex" ];
      EnvironmentFile = "-${config.xdg.dataHome}/hex/session.env";
      TimeoutStartSec = 35;
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 30;
      UMask = "0077";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  systemd.user.services.procheiro = {
    Unit = {
      Description = "Procheiro clipboard history server";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${procheiro}/bin/procheiro serve";
      Restart = "on-failure";
      RestartSec = 1;
      RuntimeDirectory = "procheiro";
      RuntimeDirectoryMode = "0700";
      UMask = "0077";
    };
    Install.WantedBy = [ "graphical-session.target" ];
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
      font-name = "Inter 11";
      monospace-font-name = "JetBrainsMono Nerd Font 11";
      clock-format = "24h";
    };
  };

  home.sessionVariables = {
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
    QT_QPA_PLATFORM = "wayland";
    GDK_BACKEND = "wayland";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    SSH_AUTH_SOCK = "/home/gec/.1password/agent.sock";
  };

  # Start 1Password with the graphical session so its SSH agent socket exists
  # after login (the nixpkgs package ships no autostart entry).
  xdg.configFile."autostart/com.onepassword.OnePassword.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=1Password
    Comment=Password manager
    Exec=/run/current-system/sw/bin/1password --silent
    Icon=1password
    Terminal=false
    StartupNotify=false
    X-GNOME-Autostart-enabled=true
  '';
}
