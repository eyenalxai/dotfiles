{ config, lib, pkgs, osConfig, ... }:

{
  imports = [
    ./common.nix
    ./desktop.nix
  ];
}
