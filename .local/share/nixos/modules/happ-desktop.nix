{ config, lib, pkgs, ... }:

let
  cfg = config.programs.happ;
in
{
  options.programs.happ = {
    enable = lib.mkEnableOption "Happ proxy desktop client and TUN daemon";

    package = lib.mkOption {
      type = lib.types.addCheck lib.types.package (
        pkg:
        let
          deps = (pkg.passthru or { }).runtimeDeps or null;
        in
        builtins.isList deps && lib.all lib.isDerivation deps
      );
      default = pkgs.localPackages.happ-desktop;
      defaultText = lib.literalExpression "pkgs.localPackages.happ-desktop";
      description = "The locally packaged Happ desktop client. It must expose passthru.runtimeDeps as a list of packages.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    # Happ hardcodes /opt/happ for its binaries, cores, and helper tools.
    # Materialize a root-owned copy only when the package changes so the
    # store stays immutable and no unprivileged user can alter root-run files.
    system.activationScripts.happ-opt = lib.stringAfter [ "stdio" ] ''
      stamp=/opt/happ/.nix-store-path
      if [ "$(cat "$stamp" 2>/dev/null)" != "${cfg.package}" ]; then
        rm -rf /opt/happ
        mkdir -p /opt/happ
        cp -r ${cfg.package}/happ/. /opt/happ/
        chown -R root:root /opt/happ
        chmod -R u=rwX,go=rX /opt/happ
        printf '%s' "${cfg.package}" > "$stamp"
      fi
    '';

    # Happ reads its hardware id from /var/lib/dbus/machine-id, which
    # dbus-broker does not create on NixOS.
    systemd.tmpfiles.rules = [
      "L+ /var/lib/dbus/machine-id - - - - /etc/machine-id"
    ];

    boot.kernelModules = [ "tun" ];
    networking.firewall.checkReversePath = "loose";
    networking.firewall.trustedInterfaces = [ "tun0" ];

    systemd.services.happd = {
      description = "Happ Process Control Daemon";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      restartTriggers = [ cfg.package ];
      path = cfg.package.passthru.runtimeDeps;
      serviceConfig = {
        Type = "simple";
        User = "root";
        Group = "root";
        ExecStart = "/opt/happ/bin/happd";
        Restart = "always";
        RestartSec = "5s";
        TimeoutStopSec = "10s";
        KillMode = "mixed";
        KillSignal = "SIGTERM";
      };
    };
  };
}
