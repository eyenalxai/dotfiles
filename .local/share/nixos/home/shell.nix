{ pkgs, ... }:

{
  # Bash remains installed as a fallback shell.
  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion = {
      enable = true;
      strategy = [ "history" "completion" ];
    };
    syntaxHighlighting.enable = true;
    history = {
      extended = true;
      share = true;
      ignoreDups = true;
      saveNoDups = true;
      expireDuplicatesFirst = true;
      size = 100000;
      save = 100000;
    };
    historySubstringSearch.enable = true;
    envExtra = ''
      export SSH_AUTH_SOCK="''${SSH_AUTH_SOCK:-/home/gec/.1password/agent.sock}"
    '';
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = false;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = false;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    enableBashIntegration = false;
    enableZshIntegration = true;
  };

  home.packages = [ pkgs.zsh-completions ];
}
