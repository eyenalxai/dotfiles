{ config, lib, ... }:

let
  pathString = lib.types.addCheck lib.types.str (
    value: builtins.match "[A-Za-z0-9._/-]+" value != null
  );
in
{
  options.desktop.workspaces = {
    slots = lib.mkOption {
      type = lib.types.ints.between 1 10;
      default = 10;
      description = "Number of workspace slots owned by each monitor block (1-10).";
    };
    visibleSlots = lib.mkOption {
      type = lib.types.ints.between 1 10;
      default = 5;
      description = "Number of workspace buttons always visible per monitor in the bar (1-10).";
    };
    stateDirName = lib.mkOption {
      type = pathString;
      default = "desktop/monitors";
      description = "Safe path under XDG_STATE_HOME used for monitor workspace assignments.";
    };
    stateFileName = lib.mkOption {
      type = pathString;
      default = "workspaces";
      description = "Safe file name holding monitor identity to workspace block assignments.";
    };
    mergedFileName = lib.mkOption {
      type = pathString;
      default = "workspaces-merged";
      description = "Safe file name holding workspace merge origins.";
    };
  };

  config.assertions = [
    {
      assertion = config.desktop.workspaces.visibleSlots <= config.desktop.workspaces.slots;
      message = "desktop.workspaces.visibleSlots must not exceed desktop.workspaces.slots.";
    }
  ];
}
