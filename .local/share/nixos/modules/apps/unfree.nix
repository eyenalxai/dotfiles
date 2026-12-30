{ lib, ... }:

{
  # Unfree allowlist: only the named proprietary packages.
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "1password"
    "1password-cli"
    "google-chrome"
    "happ-desktop"
    "steam"
    "steam-unwrapped"
  ];
}
