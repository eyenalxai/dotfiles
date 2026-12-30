let
  palette = import ./palette.nix;
in
{
  cBase = palette.base;
  cMantle = palette.mantle;
  cSurface0 = palette.surface0;
  cSurface1 = palette.surface1;
  cText = palette.text;
  cSubtext = palette.subtext;
  cOverlay = palette.overlay;
  cBlue = palette.blue;
  cGreen = palette.green;
  cRed = palette.red;
  cPeach = palette.peach;
  cMauve = palette.mauve;
}
