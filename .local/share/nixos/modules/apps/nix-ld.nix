{ pkgs, ... }:

{
  # Runtime-downloaded CEF browser and Office preview engines used by
  # OpenCode Desktop need the FHS loader from nix-ld.
  programs.nix-ld = {
    enable = true;
    libraries = pkgs.localPackages.opencode-desktop.passthru.nixLdLibraries;
  };
}
