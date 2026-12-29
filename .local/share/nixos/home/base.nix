{ config, pkgs, ... }:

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
    extraConfig = {
      SCREENSHOTS = "$HOME/Pictures/Screenshots";
    };
  };
  xdg.configFile."opencode/opencode.json".source =
    let
      base = builtins.fromJSON (builtins.readFile ./opencode.json);
    in
    pkgs.writeText "opencode.json" (builtins.toJSON (
      pkgs.lib.recursiveUpdate base {
        mcp.servers.browse = {
          type = "local";
          command = [
            "${pkgs.localPackages.browse}/bin/browse"
            "mcp"
          ];
          cwd = "/home/gec";
          pool = true;
        };
        mcp.servers.railway = {
          type = "local";
          command = [
            "railway"
            "mcp"
          ];
        };
      }
    ));

  xdg.configFile."opencode/skills/use-railway".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/skills/use-railway";

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        IdentityAgent = "~/.1password/agent.sock";
      };
      "github.com" = {
        User = "git";
      };
      "gitlab.com" = {
        User = "git";
      };
    };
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
