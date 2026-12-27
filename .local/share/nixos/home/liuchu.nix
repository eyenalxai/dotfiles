{ ... }:

{
  imports = [
    ./common.nix
    ./desktop.nix
    ./apps.nix
  ];

  desktop.quickshell.showBattery = false;

  desktop.hyprland.host = {
    monitorScale = "auto";
    touchpadNaturalScroll = false;
    touchpadScrollFactor = 1.0;
    touchpadClickfingerBehavior = false;
    touchpadTapToClick = true;
    brightnessDevice = null;
    keyboardKeymap = null;
  };
}
