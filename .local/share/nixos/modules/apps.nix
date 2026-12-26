{ config, lib, pkgs, ... }:

let
  opencode = pkgs.callPackage ../pkgs/opencode { };
  opencode-desktop = pkgs.callPackage ../pkgs/opencode-desktop { inherit opencode; };
in
{
  imports = [ ./happ-desktop.nix ];

  # Unfree allowlist: only the named proprietary packages.
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "1password"
    "happ-desktop"
  ];

  programs.gnupg.agent = {
    enable = true;
    # pinentry-gnome3 is built with libsecret: passphrases can be saved to the
    # unlocked default keyring (pinentry external-cache protocol).
    pinentryPackage = pkgs.pinentry-gnome3;
  };

  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "gec" ];
    # Browser binary names allowed to connect to 1Password (writes
    # /etc/1password/custom_allowed_browsers, see 1Password docs).
    customAllowedBrowsers = [ "helium" ];
  };

  programs.amnezia-vpn = {
    enable = true;
    # Local copy of the nixpkgs recipe with the AGW public keys stripped of
    # their trailing newline; the nixpkgs build times out on API requests (1103).
    package = pkgs.callPackage ../pkgs/amnezia-vpn { };
  };

  programs.happ.enable = true;

  # Runtime-downloaded CEF browser and Office preview engines used by
  # OpenCode Desktop need the FHS loader from nix-ld.
  programs.nix-ld = {
    enable = true;
    libraries = opencode-desktop.passthru.nixLdLibraries;
  };

  # 1Password runs in the graphical session and owns the SSH agent socket.
  environment.sessionVariables.SSH_AUTH_SOCK = "/home/gec/.1password/agent.sock";
}
