{ pkgs, ... }:

let
  secretsDir = "/home/gec/.local/share/secrets";
  secretScript = pkgs.writeShellApplication {
    name = "gec-secrets";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      set -eu
      umask 077

      install_secret() {
        src="$1"
        dst="$2"
        if [ -r "$src" ]; then
          install -m 0600 -o root -g root "$src" "$dst"
        elif [ -e "$dst" ]; then
          chmod 0600 "$dst"
          chown root:root "$dst"
        else
          echo "gec-secrets: missing source $src; keeping any existing $dst" >&2
        fi
      }

      install -d -m 0700 -o root -g root /var/lib/iwd
      chmod 700 /var/lib/iwd
      install_secret "${secretsDir}/shared/iwd-home-network.psk" "/var/lib/iwd/Home Network.psk"
      install_secret "${secretsDir}/shared/gec-password.hash" "/var/lib/gec-password.hash"
    '';
  };
in
{
  users.mutableUsers = true;
  users.users.gec.hashedPasswordFile = "/var/lib/gec-password.hash";

  systemd.services.gec-secrets = {
    description = "Install root-only secrets decrypted from the yadm archive";
    wantedBy = [ "multi-user.target" ];
    unitConfig = {
      RequiresMountsFor = [ "/home/gec" ];
      After = [ "home.mount" "local-fs.target" ];
      Before = [ "iwd.service" ];
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = false;
      UMask = "0077";
      ExecStart = "${secretScript}/bin/gec-secrets";
    };
  };
}
