{ config, lib, pkgs, osConfig, ... }:

{
  imports = [
    ./common.nix
    ./desktop.nix
    ./apps.nix
  ];
}
