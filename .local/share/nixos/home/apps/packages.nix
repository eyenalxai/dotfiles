{ pkgs, ... }:

{
  home.packages = [
    pkgs.localPackages.opencode-desktop
    pkgs.localPackages.opencode
    pkgs.localPackages.bun
    pkgs.localPackages.rata
    pkgs.localPackages.browse
    pkgs.localPackages.helium-browser
    pkgs.google-chrome
    pkgs.qbittorrent
    pkgs.haruna
    pkgs.localPackages.blood
    pkgs.localPackages.blood.lld
    pkgs.localPackages.hex
    pkgs.localPackages.procheiro
    pkgs.localPackages.iyakki
    pkgs.python3
    pkgs.yt-dlp
    pkgs.zed-editor
    pkgs.lazygit
    pkgs.railway
    pkgs.jq
    pkgs.ripgrep
    pkgs.shellcheck
  ];
}
