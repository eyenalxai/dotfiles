let
  palette = import ../../palette.nix;
in
{
  programs.ghostty = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      theme = "catppuccin-mocha";
      font-family = "GeistMono Nerd Font";
      font-size = 11;
      window-padding-x = 12;
      window-padding-y = 10;
      cursor-style = "block";
      mouse-hide-while-typing = true;
      confirm-close-surface = false;
      copy-on-select = "clipboard";
      selection-clear-on-copy = true;
      keybind = [
        "performable:ctrl+c=copy_to_clipboard"
        "ctrl+v=paste_from_clipboard"
      ];
    };
    themes.catppuccin-mocha = {
      palette = [
        "0=#${palette.surface1}"
        "1=#${palette.red}"
        "2=#${palette.green}"
        "3=#${palette.yellow}"
        "4=#${palette.blue}"
        "5=#${palette.pink}"
        "6=#${palette.teal}"
        "7=#${palette.subtext1}"
        "8=#${palette.surface2}"
        "9=#${palette.red}"
        "10=#${palette.green}"
        "11=#${palette.yellow}"
        "12=#${palette.blue}"
        "13=#${palette.pink}"
        "14=#${palette.teal}"
        "15=#${palette.subtext}"
      ];
      background = palette.base;
      foreground = palette.text;
      cursor-color = palette.rosewater;
      selection-background = palette.selection;
      selection-foreground = palette.text;
    };
  };
}
