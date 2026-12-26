{ lib, ... }:

{
  # Unfree allowlist: only the named proprietary packages.
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "1password"
    "google-chrome"
    "happ-desktop"
  ];
}
