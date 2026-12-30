package.path = "./?.lua;" .. package.path
local host = require("host")
local workspace_config = assert(host.workspaces, "generated host.lua must include workspaces config")
local slots = assert(workspace_config.slots, "workspace slots must be configured")
assert(workspace_config.stateDirName == "desktop/monitors", "generated host.lua must include state dir")
assert(workspace_config.stateFileName == "workspaces", "generated host.lua must include state file")
assert(workspace_config.mergedFileName == "workspaces-merged", "generated host.lua must include merged file")

local monitors = {
  { name = "eDP-1", description = "Panel", id = 1, is_mirror = false, focused = true, active_workspace = nil },
  { name = "HDMI-A-1", description = "ExternalDup", id = 2, is_mirror = false, focused = false, active_workspace = nil },
  { name = "DP-2", description = "MonitorB", id = 3, is_mirror = false, focused = false, active_workspace = nil },
}

hl = {
  on = function() end,
  get_monitors = function() return monitors end,
  get_workspaces = function() return {} end,
  get_workspace = function() return nil end,
  get_monitor = function() return nil end,
  get_active_monitor = function() return monitors[1] end,
  get_active_window = function() return nil end,
  dispatch = function() end,
}

local state_home = assert(os.getenv("XDG_STATE_HOME"), "XDG_STATE_HOME must be set")
local state_dir = state_home .. "/" .. workspace_config.stateDirName
local state_file = state_dir .. "/" .. workspace_config.stateFileName
assert(os.execute("mkdir -p '" .. state_dir .. "'"))
local f = assert(io.open(state_file, "w"))
f:write("0\teDP-1\tPanel\n")
f:write("0\tHDMI-A-1\tExternalDup\n")
f:write("2\teDP-1\tDuplicateConnector\n")
f:write("3\t\tUnpluggedMonitor\n")
f:write("1\tDP-2\tMonit")
f:close()

local M = assert(dofile(assert(arg[1], "workspaces.lua path required")))

assert(M.slots == nil, "dead slots export should be gone")
assert(M.identities == nil, "dead identities export should be gone")
assert(M.move_to_monitor == nil, "dead move_to_monitor export should be gone")
assert(M.move_window_to_monitor == nil, "dead move_window_to_monitor export should be gone")

assert(M.workspace_id(monitors[1], 3) == 3, "panel should keep block 0")
assert(M.workspace_id(monitors[2], 1) == slots + 1, "duplicate block must be rejected and external monitor assigned block 1")
assert(M.workspace_id(monitors[3], 2) == 2 * slots + 2, "truncated line must be dropped and monitor B assigned block 2")

local tmp = io.open(state_file .. ".tmp", "r")
if tmp then
  tmp:close()
end
assert(tmp == nil, "atomic temp file should not remain")

local final = assert(io.open(state_file, "r"))
local text = final:read("*a")
final:close()
assert(text:find("1\tHDMI-A-1\tExternalDup", 1, true), "state file should contain the deduplicated block")
assert(text:find("2\tDP-2\tMonitorB", 1, true), "state file should contain the recovered monitor block")
assert(text:find("3\t\tUnpluggedMonitor", 1, true), "state file should retain an empty-connector monitor")
assert(not text:find("DuplicateConnector", 1, true), "duplicate connector rows must be rejected")

print("workspace state tests passed")
