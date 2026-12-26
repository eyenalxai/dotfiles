{ pkgs, ... }:

{
  # zsh is the default login shell; existing sessions keep their current shell
  # until a new login or reboot. Home Manager configures the interactive shell.
  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
    promptInit = "";
  };

  users.users.gec.shell = pkgs.zsh;
}
