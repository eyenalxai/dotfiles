{ pkgs, ... }:

let
  keymapSymbols = pkgs.writeText "aurora-xkb-symbols" ''
    partial modifier_keys
    xkb_symbols "mac_remap" {
        override key <LALT> { [ Super_L ] };
        override key <RALT> { [ Super_R ] };
        override key <LWIN> { [ Control_L ] };
        override key <RWIN> { [ Control_R ] };
        override key <LCTL> { [ Alt_L ] };
        override key <RCTL> { [ Alt_R ] };
        modifier_map Mod4 { <LALT>, <RALT> };
        modifier_map Control { <LWIN>, <RWIN> };
        modifier_map Mod1 { <LCTL>, <RCTL> };
    };
  '';

  keymapSource = pkgs.writeText "aurora-keymap-source.xkb" ''
    xkb_keymap {
      xkb_keycodes { include "evdev+aliases(qwerty)" };
      xkb_types { include "complete" };
      xkb_compat { include "complete" };
      xkb_symbols { include "pc+us+ru:2+inet(evdev)+group(caps_toggle)+aurora(mac_remap)" };
      xkb_geometry { include "pc(pc105)" };
    };
  '';

  keymap = pkgs.runCommand "aurora-xkb-keymap.xkb" {
    nativeBuildInputs = [ pkgs.libxkbcommon ];
  } ''
    mkdir -p xkb/symbols
    cp ${keymapSymbols} xkb/symbols/aurora
    xkbcli compile-keymap \
      --include "$PWD/xkb" \
      --include-defaults \
      --from-xkb ${keymapSource} > "$out"
  '';
in
{
  imports = [
    ./common.nix
    ./desktop.nix
    ./apps.nix
  ];

  desktop.quickshell.showBattery = true;

  desktop.hyprland.host = {
    monitorScale = 1.6;
    touchpadNaturalScroll = true;
    touchpadScrollFactor = 0.25;
    touchpadClickfingerBehavior = true;
    touchpadTapToClick = false;
    brightnessDevice = "apple-panel-bl";
    keyboardKeymap = {
      device = "apple-spi-keyboard";
      file = keymap;
    };
  };

  # Keep the built-in microphone as the default source (the Aurora mic chain
  # gives sgv2.mic.j313 priority.session 2005, while Bluetooth inputs are
  # lowered below it) and keep Bluetooth audio in high-quality stereo.
  xdg.configFile."wireplumber/wireplumber.conf.d/99-aurora-audio.conf".text = ''
    wireplumber.settings = {
      bluetooth.autoswitch-to-headset-profile = false
      bluetooth.use-persistent-storage = false
      bluetooth.profile-preference = "quality"
      device.restore-profile = false
      node.restore-default-targets = false
    }
    monitor.bluez.rules = [
      {
        matches = [
          { node.name = "~bluez_input.*" }
        ]
        actions = {
          update-props = {
            priority.session = 100
          }
        }
      }
    ]
  '';
}
