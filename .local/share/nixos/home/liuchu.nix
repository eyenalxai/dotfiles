{ ... }:

{
  imports = [
    ./common.nix
    ./desktop.nix
    ./apps.nix
  ];

  desktop.hyprland.host = {
    monitorScale = "auto";
    touchpadNaturalScroll = false;
    touchpadScrollFactor = 1.0;
    keyboardKeymap = null;
  };
}
