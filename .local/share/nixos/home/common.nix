{ config, lib, pkgs, osConfig, ... }:

{
  home.username = "gec";
  home.homeDirectory = "/home/gec";
  home.stateVersion = "26.11";

  home.packages = [
    pkgs.yadm
    pkgs.gnupg
    pkgs.libsecret
    pkgs.gh
  ];

  xdg.enable = true;
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
  xdg.configFile."opencode/opencode.json".source = ./opencode.json;

  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Sax Dhiut";
        email = "mail@iyxeyl.me";
        signingKey = "73A009C53307698E2D92F8FD62D6F8BFF51C0DA9";
      };
      commit.gpgsign = true;
      init.defaultBranch = "main";
    };
  };

  home.sessionVariables = {
    QT_QPA_PLATFORM = "wayland";
    GDK_BACKEND = "wayland";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };
}
