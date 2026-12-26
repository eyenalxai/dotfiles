{ config, lib, pkgs, ... }:

let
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
in
{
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
      ExecStart = "${pkgs.localPackages.hex}/bin/hex service";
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
      ExecStart = "${pkgs.localPackages.procheiro}/bin/procheiro serve";
      Restart = "on-failure";
      RestartSec = 1;
      RuntimeDirectory = "procheiro";
      RuntimeDirectoryMode = "0700";
      UMask = "0077";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
