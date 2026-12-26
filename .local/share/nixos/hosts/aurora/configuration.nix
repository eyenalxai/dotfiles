# Aurora host configuration entrypoint. The installer-generated machine.nix
# holds filesystem identities and profile defaults; keep it unchanged across
# normal configuration changes and import it alongside the shared modules.
{ lib, pkgs, ... }:

{
  imports = [ ./machine.nix ];

  networking.hostName = "aurora";
  aurora.firstboot.passwordHooks = false;

  # OpenSSH starts at boot through Aurora's declarative option; key-only auth
  # and the authorized SSH Personal key come from the shared NixOS module.
  aurora.openssh.startAtBoot = true;

  # Aurora updates read and write this flake at its home-directory path.
  aurora.update.flake = "/home/gec/.local/share/nixos#aurora";

  users.users."gec" = {
    isNormalUser = true;
    extraGroups = [ "wheel" "video" "render" "audio" "input" "bluetooth" ];
    hashedPasswordFile = "/var/lib/aurora/owner-password.hash";
  };
}
