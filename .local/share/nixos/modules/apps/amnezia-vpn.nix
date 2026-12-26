{ pkgs, ... }:

{
  programs.amnezia-vpn = {
    enable = true;
    package = pkgs.localPackages.amnezia-vpn;
  };
}
