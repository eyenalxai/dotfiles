{ config, lib, pkgs, ... }:

let
  palette = import ../../palette.nix;
  networkStatus = pkgs.writeShellApplication {
    name = "desktop-network-status";
    runtimeInputs = [
      pkgs.iproute2
      pkgs.iwd
      pkgs.gawk
      pkgs.coreutils
    ];
    text = ''
      set -eu

      # Physical default routes only: IPv4 and IPv6 default routes are merged so
      # either address family can identify the primary link. VPN/tunnel devices
      # are skipped because they are neither wireless nor physical type-1 links.
      candidates="$(
        {
          ip -o -4 route show default 2>/dev/null || true
          ip -o -6 route show default 2>/dev/null || true
        } | gawk '
          {
            dev = ""; metric = 0;
            for (i = 1; i <= NF; i++) {
              if ($i == "dev" && i < NF) dev = $(i + 1);
              if ($i == "metric" && i < NF) metric = $(i + 1);
            }
            if (dev != "") printf "%010d\t%s\n", metric + 0, dev;
          }
        ' | sort -n
      )"

      chosen_dev=""
      chosen_kind=""
      while IFS=$'\t' read -r _metric dev; do
        [ -n "$dev" ] || continue
        if [ -e "/sys/class/net/$dev/wireless" ] || [ -e "/sys/class/net/$dev/phy80211" ]; then
          chosen_kind="wifi"
          chosen_dev="$dev"
          break
        fi
        if [ -e "/sys/class/net/$dev/device" ] && [ "$(cat "/sys/class/net/$dev/type" 2>/dev/null || printf 0)" = "1" ]; then
          chosen_kind="wired"
          chosen_dev="$dev"
          break
        fi
      done <<< "$candidates"

      if [ -z "$chosen_kind" ]; then
        printf 'disconnected\t\tdisconnected\n'
        exit 0
      fi

      if [ "$chosen_kind" = "wired" ]; then
        printf 'wired\t%s\twired\n' "$chosen_dev"
        exit 0
      fi

      label="Wi-Fi"
      if command -v iwctl >/dev/null 2>&1; then
        output="$(iwctl station "$chosen_dev" show 2>/dev/null || true)"
        clean="$(printf '%s\n' "$output" | gawk '{ gsub(/\033\[[0-9;]*[A-Za-z]/, ""); gsub(/\r/, ""); print }')"
        state="$(printf '%s\n' "$clean" | gawk '/^[[:space:]]*State[[:space:]]/ { print $2; exit }')"
        ssid="$(printf '%s\n' "$clean" | gawk '
          /^[[:space:]]*Connected network[[:space:]]/ {
            sub(/^[[:space:]]*Connected network[[:space:]]+/, "");
            sub(/[[:space:]]*$/, "");
            gsub(/[\t\r\n]+/, " ");
            print;
            exit;
          }
        ')"
        if [ "$state" = "connected" ] && [ -n "$ssid" ]; then
          label="$ssid"
        fi
      fi

      printf 'wifi\t%s\t%s\n' "$chosen_dev" "$label"
    '';
  };

  quickshellConfig = pkgs.runCommand "quickshell-desktop-config" { } ''
    mkdir -p "$out"
    cp -r --no-preserve=mode ${../quickshell}/. "$out"/
    cat > "$out/HostConfig.qml" <<'HOST_CONFIG_EOF'
    import QtQuick

    QtObject {
        readonly property bool showBattery: ${lib.boolToString config.desktop.quickshell.showBattery};
        readonly property int workspaceSlots: ${toString config.desktop.workspaces.slots};
        readonly property int workspaceVisibleSlots: ${toString config.desktop.workspaces.visibleSlots};
        readonly property string workspaceStateDirName: "${config.desktop.workspaces.stateDirName}";
        readonly property string workspaceStateFileName: "${config.desktop.workspaces.stateFileName}";
        readonly property color cBase: "#${palette.base}";
        readonly property color cMantle: "#${palette.mantle}";
        readonly property color cSurface0: "#${palette.surface0}";
        readonly property color cSurface1: "#${palette.surface1}";
        readonly property color cText: "#${palette.text}";
        readonly property color cSubtext: "#${palette.subtext}";
        readonly property color cOverlay: "#${palette.overlay}";
        readonly property color cBlue: "#${palette.blue}";
        readonly property color cGreen: "#${palette.green}";
        readonly property color cRed: "#${palette.red}";
        readonly property color cPeach: "#${palette.peach}";
        readonly property color cMauve: "#${palette.mauve}";
    }
    HOST_CONFIG_EOF
  '';
in
{
  options.desktop.quickshell.showBattery = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Whether to show the battery indicator in the Quickshell desktop bar.";
  };

  config = {
    home.packages = [ networkStatus ];

    programs.quickshell = {
      enable = true;
      configs."desktop" = quickshellConfig;
      activeConfig = "desktop";
      systemd.enable = true;
      systemd.target = "graphical-session.target";
    };

    # Stop Quickshell with the graphical session so logout cannot turn a
    # missing WAYLAND_DISPLAY into a failed restart loop.
    systemd.user.services.quickshell.Unit.PartOf = [ "graphical-session.target" ];
  };
}
