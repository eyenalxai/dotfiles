{ lib, ... }:

{
  programs.happ.enable = lib.mkDefault true;

  imports = [
    ./apps/amnezia-vpn.nix
    ./apps/gpg.nix
    ./apps/nix-ld.nix
    ./apps/onepassword.nix
    ./apps/opencode.nix
    ./apps/podman.nix
    ./apps/unfree.nix
    ./happ-desktop.nix
  ];
}
