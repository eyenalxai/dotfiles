{ config, lib, ... }:

{
  options.my.opencode = {
    port = lib.mkOption {
      type = lib.types.port;
      default = 49374;
      description = "TCP port used by the OpenCode managed service.";
    };
    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Open the configured OpenCode port on all interfaces.";
    };
  };

  config = {
    networking.firewall.allowedTCPPorts = lib.optional config.my.opencode.openFirewall config.my.opencode.port;
  };
}
