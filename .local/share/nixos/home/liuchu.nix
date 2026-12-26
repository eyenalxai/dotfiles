{ config, lib, pkgs, osConfig, iyakkiSrc, ... }:

let
  hex = pkgs.callPackage ../pkgs/hex { };
  procheiro = pkgs.callPackage ../pkgs/procheiro { };
  iyakki = pkgs.callPackage ../pkgs/iyakki { inherit iyakkiSrc; };
  bun = pkgs.callPackage ../pkgs/bun { };
  rata = pkgs.callPackage ../pkgs/rata { inherit bun; };
  opencode = pkgs.callPackage ../pkgs/opencode { };
  opencode-desktop = pkgs.callPackage ../pkgs/opencode-desktop { inherit opencode; };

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
in
{
  imports = [
    ./common.nix
    ./desktop.nix
  ];

  home.packages = [
    opencode-desktop
    bun
    rata
    (pkgs.callPackage ../pkgs/helium-browser { })
    pkgs.blood
    pkgs.blood.lld
    blood019
    bloodDev019
    hex
    procheiro
    iyakki
  ];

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

  home.sessionVariables.SSH_AUTH_SOCK = "/home/gec/.1password/agent.sock";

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
}
