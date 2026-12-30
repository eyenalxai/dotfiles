{ lib, ... }:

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
      type = lib.types.str;
      default = "desktop/monitors";
      description = "State directory under XDG_STATE_HOME used for monitor workspace assignments.";
    };
    stateFileName = lib.mkOption {
      type = lib.types.str;
      default = "workspaces";
      description = "File name holding monitor identity to workspace block assignments.";
    };
    mergedFileName = lib.mkOption {
      type = lib.types.str;
      default = "workspaces-merged";
      description = "File name holding workspace merge origins.";
    };
  };
}
