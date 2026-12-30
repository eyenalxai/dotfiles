{ config, lib, ... }:

let
  segment = "[A-Za-z0-9._-]+";
  directoryString = lib.types.addCheck lib.types.str (
    value:
    let
      parts = lib.splitString "/" value;
    in
    value != ""
    && lib.all (part: part != "" && part != "." && part != ".." && builtins.match segment part != null) parts
  );
  fileName = lib.types.addCheck lib.types.str (
    value: builtins.match segment value != null && value != "." && value != ".."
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
      type = directoryString;
      default = "desktop/monitors";
      description = "Safe relative directory under XDG_STATE_HOME used for monitor workspace assignments.";
    };
    stateFileName = lib.mkOption {
      type = fileName;
      default = "workspaces";
      description = "Safe file name holding monitor identity to workspace block assignments.";
    };
    mergedFileName = lib.mkOption {
      type = fileName;
      default = "workspaces-merged";
      description = "Safe file name holding workspace merge origins.";
    };
  };

  config.assertions = [
    {
      assertion = config.desktop.workspaces.visibleSlots <= config.desktop.workspaces.slots;
      message = "desktop.workspaces.visibleSlots must not exceed desktop.workspaces.slots.";
    }
    {
      assertion =
        config.desktop.workspaces.stateFileName != config.desktop.workspaces.mergedFileName
        && config.desktop.workspaces.mergedFileName != "${config.desktop.workspaces.stateFileName}.tmp"
        && config.desktop.workspaces.stateFileName != "${config.desktop.workspaces.mergedFileName}.tmp";
      message = "desktop.workspaces state and merged file names must be distinct and must not collide with temporary files.";
    }
  ];
}
