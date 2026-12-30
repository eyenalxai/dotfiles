{ user, config, lib, ... }:

let
  cfg = config.my.user;
in
{
  options.my.user = {
    name = lib.mkOption {
      type = lib.types.str;
      default = user.name;
      description = "Primary system and Home Manager user name.";
    };
    home = lib.mkOption {
      type = lib.types.str;
      default = user.home;
      description = "Home directory for the primary user.";
    };
    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = user.extraGroups;
      description = "Supplementary groups for the primary user.";
    };
    passwordFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = user.passwordFile;
      defaultText = lib.literalExpression "user.passwordFile";
      description = "Optional root-readable file containing the initial hashed password.";
    };
  };

  config = {
    users.users.${cfg.name} = {
      isNormalUser = true;
      inherit (cfg) extraGroups;
    }
    // lib.optionalAttrs (cfg.passwordFile != null) {
      hashedPasswordFile = cfg.passwordFile;
    };

    warnings = lib.optional (config.users.mutableUsers && cfg.passwordFile == null)
      "User ${cfg.name} has no declarative password file; /etc/shadow must preserve a password or hyprlock authentication will fail on a fresh install.";
  };
}
