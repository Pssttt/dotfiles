-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable only the preinstalled app/webapp bindings, set this in the same
-- place in ~/.config/hypr/hyprland.lua:
--   omarchy_preinstalled_bindings = false

-- Add a new binding. xdg-terminal-exec opens the default terminal.
-- o.bind("SUPER + SHIFT + R", "SSH", "xdg-terminal-exec -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- Globe/Fn key switches input language on a tap only, replacing SUPER + I.
-- Holding Globe as an Fn modifier with another key won't switch languages.
local globe_chord = false
local globe_held = false

hl.on("input.keyboard.key", function(keycode, _, state)
  -- XF86Fn is XKB keycode 472 (evdev KEY_FN 464).
  if keycode == 472 or keycode == 464 then
    if state == 1 then
      globe_held = true
      globe_chord = false
    elseif state == 0 then
      globe_held = false
    end
  elseif globe_held and state == 1 then
    globe_chord = true
  end
end)

o.bind("XF86Fn", "Switch input language", function()
  if not globe_chord then
    hl.exec_cmd("omarchy-input-method cycle")
  end
end, { release = true, transparent = true })

hl.unbind("SUPER + I")

-- Send physical XKB codes so clipboard shortcuts also work on the Myanmar layout.
local function clipboard_key(code, terminal_shift)
  return function()
    local mods = "CTRL"
    local window = hl.get_active_window()
    if terminal_shift and window then
      for _, tag in ipairs(window.tags or {}) do
        if tag == "terminal" or tag == "terminal*" then
          mods = "CTRL SHIFT"
          break
        end
      end
    end
    -- Keep Omarchy's delayed release to avoid stuck keys.
    local function send(state)
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = "code:" .. code, state = state }))
    end
    send("down")
    hl.timer(function() send("up") end, { timeout = 50, type = "oneshot" })
  end
end

o.universal_paste = clipboard_key(55, true)
o.rebind("SUPER + A", "Select all", clipboard_key(38))
o.rebind("SUPER + C", "Universal copy", clipboard_key(54, true))
o.rebind("SUPER + V", "Universal paste", o.universal_paste)
o.rebind("SUPER + X", "Universal cut", clipboard_key(53))

-- Omarchy's layout toggle script silently exits on named workspaces (negative
-- id), which the AeroSpace-style workspace layout uses. Handle those here with
-- dwindle <-> scrolling; numbered workspaces keep Omarchy's full cycle.
local function toggle_workspace_layout(back)
  local ws = hl.get_active_workspace()
  if not ws or ws.id or ws.special then
    hl.exec_cmd("omarchy-hyprland-workspace-layout-toggle" .. (back and " back" or ""))
    return
  end

  local selector = "name:" .. ws.name
  local current = (ws.tiled_layout == "scrolling") and "scrolling" or "dwindle"
  local next_mode = (current == "dwindle") and "scrolling" or "dwindle"
  o.workspace_mode({ workspace = selector, mode = next_mode })

  local state = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")

  -- Persist the named workspace's mode for reloads.
  local file = state .. "/omarchy/workspace-layouts/name-" .. ws.name .. ".lua"
  local f = io.open(file, "w")
  if f then
    f:write('o.workspace_mode({ workspace = "' .. selector .. '", mode = "' .. next_mode .. '" })\n')
    f:close()
  end

  -- Use Omarchy's standard layout notification: localized text, same glyph,
  -- replacing the previous layout notification instead of stacking.
  local i18n_key = (next_mode == "scrolling") and "layout.workspaceScrolling" or "layout.workspaceTiling"
  local notif_state = state .. "/omarchy/workspace-layout-notification"
  local last = "0"
  local prev = io.open(notif_state, "r")
  if prev then
    local line = prev:read("*l")
    prev:close()
    if line and line:match("^%d+$") then
      last = line
    end
  end
  local pipe = io.popen('timeout 0.5 omarchy-notification-send -p -r "' .. last .. '" -g 󱂬 "$(omarchy-i18n ' .. i18n_key .. ')"')
  local id = pipe and pipe:read("*l") or nil
  if pipe then
    pipe:close()
  end
  if id and id:match("^%d+$") then
    local nf = io.open(notif_state, "w")
    if nf then
      nf:write(id .. "\n")
      nf:close()
    end
  end
end

o.rebind("SUPER + L", "Cycle workspace layout", function() toggle_workspace_layout(false) end)
o.rebind("SUPER + ALT + L", "Cycle workspace layout back", function() toggle_workspace_layout(true) end)

-- Resolve directions using the tiled layout before transferring Full width.
local function focus_tile(direction)
  return function()
    local source = hl.get_active_window()
    local transfer = source and not source.floating and source.fullscreen == 1
    if transfer then
      hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = source }))
    end

    hl.dispatch(hl.dsp.focus({ direction = direction }))

    if transfer then
      local target = hl.get_active_window()
      -- Keep Full width on the original tile at an edge or across monitors.
      if not target or target.floating or target.workspace.name ~= source.workspace.name then
        target = source
      end
      if target.fullscreen == 0 then
        hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "set", window = target }))
      end
    end
  end
end

-- Keep Enter (terminal) and Shift+Enter/F/N/T (browser/files/editor/btop) with Super.
hl.unbind("SUPER + ALT + SHIFT + F")
hl.unbind("SUPER + SHIFT + B")
hl.unbind("SUPER + SHIFT + ALT + B")

o.bind("SUPER + SHIFT + D", "Discord", "vesktop")
o.bind("SUPER + SHIFT + Q", "Calculator", "omacalc")
o.bind("SUPER + SHIFT + O", "Obsidian", { launch = "obsidian", focus = [[^(md\.obsidian\.)?obsidian$]] })
o.bind("SUPER + SHIFT + W", "Omawrite", { launch = "omawrite", focus = "^omawrite$" })
o.bind("SUPER + SHIFT + Y", "YouTube", { webapp = "https://youtube.com/" })

o.rebind("ALT + H", "Focus on left window", focus_tile("l"))
o.rebind("ALT + J", "Focus on below window", focus_tile("d"))
o.rebind("ALT + K", "Focus on above window", focus_tile("u"))
o.rebind("ALT + L", "Focus on right window", focus_tile("r"))

-- Keep numbered workspaces 1-3. Omarchy uses XKB codes 13-19 for 4 through 0.
for code = 13, 19 do
  local key = "code:" .. code
  hl.unbind("SUPER + " .. key)
  hl.unbind("SUPER + SHIFT + ALT + " .. key)
  if code > 14 then
    hl.unbind("SUPER + SHIFT + " .. key)
  end
end

-- Smart picker: drag a region or click a window. code:13 is the 4 key.
o.rebind("SUPER + SHIFT + code:13", "Screenshot (copy only)", "omarchy capture screenshot smart copy")
o.rebind("SUPER + SHIFT + code:14", "Extract text (OCR)", "omarchy-capture-text")
o.rebind("SUPER + CTRL + ALT + C", "Screenshot (save and copy)", "omarchy capture screenshot smart save copy")
