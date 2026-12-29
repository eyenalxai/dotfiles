{ lib, ... }:

{
  programs._1password.enable = true;

  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "gec" ];
    # Browser binary names allowed to connect to 1Password (writes
    # /etc/1password/custom_allowed_browsers, see 1Password docs).
    customAllowedBrowsers = [ "helium" ];
  };

  # 1Password runs in the graphical session and owns the SSH agent socket.
  # Keep the PAM default for session environments, but suppress the
  # unconditional shell export so forwarded SSH agent sockets survive.
  environment.sessionVariables.SSH_AUTH_SOCK = "/home/gec/.1password/agent.sock";
  environment.variables.SSH_AUTH_SOCK = lib.mkForce null;
}
