{ ... }:

{
  xdg.configFile."autostart/com.onepassword.OnePassword.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=1Password
    Comment=Password manager
    Exec=/run/current-system/sw/bin/1password --silent
    Icon=1password
    Terminal=false
    StartupNotify=false
    X-GNOME-Autostart-enabled=true
  '';

  home.sessionVariables.SSH_AUTH_SOCK = "/home/gec/.1password/agent.sock";
}
