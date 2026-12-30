{ config, pkgs, lib, ... }:

let
  fzfTabRev = "24105b15714bfec37989ed5c5b6e60f572253019";
  antidoteBundle = "Aloxaf/fzf-tab pin:${fzfTabRev}\n";
  antidoteBundleFile = pkgs.writeText "zsh-antidote-bundle.txt" antidoteBundle;
  antidoteStaticFile =
    "\${XDG_CACHE_HOME:-$HOME/.cache}/antidote/static-"
    + builtins.substring 0 12 (builtins.hashString "sha256" antidoteBundle)
    + ".zsh";
in
{
  # Bash remains installed as a fallback shell.
  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    defaultKeymap = "emacs";
    shellAliases = {
      npx = "bunx";
      docker = "podman";
    };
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
    # Wire Antidote manually so plugins load after compinit and its static
    # load file stays in the XDG cache instead of the HM module's /tmp file.
    initContent = lib.mkMerge [
      (lib.mkOrder 550 ''
        # Case-insensitive completion with a selectable menu.
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
        zstyle ':completion:*' menu select

        # Word, line, home, end, and delete bindings across terminal dialects.
        for km in emacs viins; do
          bindkey -M $km '^[[1;5C' forward-word
          bindkey -M $km '^[[1;5D' backward-word
          bindkey -M $km '^[[1;3C' forward-word
          bindkey -M $km '^[[1;3D' backward-word
          bindkey -M $km '^[[5C' forward-word
          bindkey -M $km '^[[5D' backward-word
          bindkey -M $km '^[Oc' forward-word
          bindkey -M $km '^[Od' backward-word
          bindkey -M $km '^[[H' beginning-of-line
          bindkey -M $km '^[OH' beginning-of-line
          bindkey -M $km '^[[1~' beginning-of-line
          bindkey -M $km '^[[1;5H' beginning-of-line
          bindkey -M $km '^[[F' end-of-line
          bindkey -M $km '^[OF' end-of-line
          bindkey -M $km '^[[4~' end-of-line
          bindkey -M $km '^[[1;5F' end-of-line
          bindkey -M $km '^H' backward-kill-word
          bindkey -M $km '^[^?' backward-kill-word
          bindkey -M $km '^[[127;5u' backward-kill-word
          bindkey -M $km '^[[127;3u' backward-kill-word
          bindkey -M $km '^[[3;5~' kill-word
          bindkey -M $km '^[[3;3~' kill-word
        done
        unset km
      '')
      (lib.mkOrder 600 ''
        # Load Antidote after compinit so extension completions register, and
        # before autosuggestions so widget wrappers such as fzf-tab load first.
        # The later fzf completion wrapper captures fzf-tab-complete as its
        # fallback, so Tab stays fzf-tab while the ** trigger keeps fzf completion.
        source ${pkgs.antidote}/share/antidote/antidote.zsh
        antidote load ${antidoteBundleFile} "${antidoteStaticFile}"
      '')
    ];
    envExtra = ''
      export SSH_AUTH_SOCK="''${SSH_AUTH_SOCK:-${config.home.homeDirectory}/.1password/agent.sock}"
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
    settings = {
      username = {
        disabled = false;
        show_always = true;
        style_root = "bold red";
        style_user = "bold blue";
        format = "[$user]($style) at ";
      };
      hostname = {
        disabled = false;
        ssh_only = false;
      };
    };
  };

  home.packages = [
    pkgs.zsh-completions
    pkgs.antidote
  ];
}
