-- Local override of default.hypr.monitor-workspaces that tolerates Hyprland
-- named workspaces (e.g. name:T, name:B). Their HL.Workspace.id is nil, which
-- made regular() compare a number with nil on startup and on reload.
--
-- Per-monitor blocks only govern numbered workspaces. Named workspaces pass
-- through untouched: regular() treats a missing id as not numbered, and
-- reconcile() leaves a monitor alone while a named workspace is in view.
-- The installed default is patched at load time so the rest of the module
-- keeps tracking upstream changes.

local path = (os.getenv("OMARCHY_PATH") or "/usr/share/omarchy")
  .. "/default/hypr/monitor-workspaces.lua"

local file, read_err = io.open(path, "r")
if not file then
  error("cannot read " .. path .. ": " .. tostring(read_err))
end
local source = file:read("*a")
file:close()

local function replace(text, needle, replacement)
  local start, finish = text:find(needle, 1, true)
  if not start then
    return nil
  end
  return text:sub(1, start - 1) .. replacement .. text:sub(finish + 1)
end

local function patch(text)
  local updated = replace(
    text,
    "return workspace and not workspace.special and workspace.id > 0",
    'return workspace and not workspace.special and type(workspace.id) == "number" and workspace.id > 0'
  )
  if not updated then
    return nil
  end

  updated = replace(
    updated,
    "      local active = monitor.active_workspace\n      local own = regular(active) and block_of_id(active.id) == block\n",
    '      local active = monitor.active_workspace\n      local named = active and not active.special and active.id == nil\n      local own = regular(active) and block_of_id(active.id) == block\n'
  )
  if not updated then
    return nil
  end

  updated = replace(
    updated,
    "      if not own and not guest then",
    "      if not named and not own and not guest then"
  )
  if not updated then
    return nil
  end

  return updated
end

local patched = patch(source)
if patched then
  source = patched
end

local chunk, compile_err = load(source, "@" .. path)
if not chunk then
  error(compile_err)
end
return chunk()
