-- Fix for workspaces coming back shifted when a monitor returns.
--
-- When a monitor goes away (unplugged, or powered off while the lid is
-- closed), Omarchy moves its workspaces onto another monitor and remembers
-- their old numbers, so it can put them back when the monitor comes back. But
-- when the monitor returns, Hyprland first parks it on an empty workspace with
-- the lowest free number, which is usually 1. Omarchy then sees that 1 is
-- taken and gives the returning workspaces different numbers instead: old 1
-- becomes 2, old 10 becomes 3, and an empty 1 is left on screen.
--
-- This wraps o.workspaces.reconcile. Before the stock restore runs, it gives
-- the empty parked workspace a different number so the old numbers are free.
-- Afterwards it shows the lowest restored workspace in place of the empty one.

local paths = require("default.hypr.paths")

local SLOTS = 10
local MERGED_FILE = paths.state_home .. "/omarchy/monitor-workspaces-merged"

local function pending_restores()
  local entries = {}
  local file = io.open(MERGED_FILE, "r")
  if not file then
    return entries
  end

  for line in file:lines() do
    local id, original, identity = line:match("^(%d+)\t(%d+)\t(.+)$")
    if id then
      entries[#entries + 1] = { id = tonumber(id), origin = tonumber(original), identity = identity }
    end
  end

  file:close()
  return entries
end

local function empty(workspace)
  return workspace and not workspace.special and (workspace.windows or 0) == 0
end

local stock_reconcile = o.workspaces.reconcile

o.workspaces.reconcile = function(added, gone)
  local monitor = added and hl.get_monitor(added)
  if not monitor then
    return stock_reconcile(added, gone)
  end

  -- The saved records that belong to the monitor that just came back.
  local description = monitor.description or ""
  local origins = {}
  local reserved = {}
  for _, entry in ipairs(pending_restores()) do
    if entry.identity:gsub(" #%d+$", "") == description and hl.get_workspace(entry.id) then
      origins[#origins + 1] = entry.origin
      reserved[entry.origin] = true
    end
  end
  table.sort(origins)

  -- Move empty workspaces away from the numbers the returning ones need.
  for _, origin in ipairs(origins) do
    local blocker = hl.get_workspace(origin)
    if empty(blocker) then
      local block = (origin - 1) // SLOTS
      for id = block * SLOTS + SLOTS, block * SLOTS + 1, -1 do
        if not reserved[id] and not hl.get_workspace(id) then
          hl.dispatch(hl.dsp.workspace.change_id({ workspace = tostring(origin), id = id }))
          break
        end
      end
    end
  end

  stock_reconcile(added, gone)

  -- Show a restored workspace on the monitor instead of the empty one.
  if #origins > 0 then
    monitor = hl.get_monitor(added)
    local first = hl.get_workspace(origins[1])
    if monitor and empty(monitor.active_workspace) and first and not empty(first)
      and first.monitor and first.monitor.name == monitor.name then
      monitor:set_workspace({ workspace = first.name })
    end
  end
end
