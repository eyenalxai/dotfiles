{ pkgs, ... }:

let
  blood019 = pkgs.writeShellScriptBin "blood-0.0.19" ''
    exec ${pkgs.localPackages.blood_0_0_19}/bin/blood "$@"
  '';

  bloodDev019 = pkgs.writeShellScriptBin "blood-dev-0.0.19" ''
    exec ${pkgs.localPackages.blood_0_0_19}/bin/blood-dev "$@"
  '';
in
{
  home.packages = [
    pkgs.localPackages.opencode-desktop
    pkgs.localPackages.opencode
    pkgs.localPackages.bun
    pkgs.localPackages.rata
    pkgs.localPackages.helium-browser
    pkgs.google-chrome
    pkgs.localPackages.blood
    pkgs.localPackages.blood.lld
    blood019
    bloodDev019
    pkgs.localPackages.hex
    pkgs.localPackages.procheiro
    pkgs.localPackages.iyakki
  ];
}
