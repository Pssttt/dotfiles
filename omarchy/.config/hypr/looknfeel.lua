-- Change the default Omarchy look'n'feel.

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- hl.config({
--   general = {
--     -- No gaps between windows or borders.
--     gaps_in = 3,
--     gaps_out = 0,
--     border_size = 2,
--
--     -- Change to niri-like side-scrolling layout.
--     -- layout = "scrolling",
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- hl.config({
--   decoration = {
--     -- Use round window corners.
--     rounding = 8,
--
--     -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
--     dim_inactive = true,
--     dim_strength = 0.15,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })
--

-- Let Hyprland center workspace warps instead of restoring old positions.
hl.config({
  cursor = {
    warp_on_change_workspace = 1,
    persistent_warps = false,
    warp_on_toggle_special = 1,
  },
})

-- AeroSpace window-lazy-center. Only keyboard-driven focus changes and newly
-- opened windows pull the pointer to the window center; mouse focus (clicking
-- or resizing a floating window) and clicks on the bar, dock or a menu leave
-- the pointer where it is.
local recent_key = false
local recent_key_generation = 0
local modifier_codes = {
  [37] = true, [105] = true, -- CTRL
  [50] = true, [62] = true,  -- SHIFT
  [64] = true, [108] = true, -- ALT
  [133] = true, [134] = true, -- SUPER
}

hl.on("input.keyboard.key", function(code, _, state)
  if state ~= 1 or modifier_codes[code] then return end
  recent_key = true
  recent_key_generation = recent_key_generation + 1
  local generation = recent_key_generation
  hl.timer(function()
    if recent_key_generation == generation then
      recent_key = false
    end
  end, { type = "oneshot", timeout = 200 })
end)

local newly_opened = {}
hl.on("window.open", function(window)
  if not window then return end
  local address = window.address
  newly_opened[address] = true
  hl.timer(function()
    newly_opened[address] = nil
  end, { type = "oneshot", timeout = 1000 })
end)

local function over_shell_layer(pos)
  for _, layer in ipairs(hl.get_layers()) do
    -- The notifications layer is a full-height click-through mask, so its
    -- rectangle says nothing about where the pointer really is.
    if layer.mapped ~= false and (layer.layer or 0) >= 2
      and layer.namespace ~= "omarchy-notifications"
      and layer.w and layer.h
      and pos.x >= layer.x and pos.x < layer.x + layer.w
      and pos.y >= layer.y and pos.y < layer.y + layer.h then
      return true
    end
  end

  return false
end

hl.on("window.active", function(window)
  local start = hl.get_cursor_pos()
  if not window or not start then return end
  local address = window.address

  -- Wait for tiling to settle. Never pull the pointer back after mouse input.
  hl.timer(function()
    local active = hl.get_active_window()
    local pos = hl.get_cursor_pos()
    if not active or active.address ~= address or not active.mapped or active.hidden then return end
    if not pos or pos.x ~= start.x or pos.y ~= start.y then return end

    local opened = newly_opened[address] == true
    if not opened and (not recent_key or over_shell_layer(pos)) then return end

    local at, size = active.at, active.size
    if size.x <= 0 or size.y <= 0 then return end

    -- Keep a click on a floating window's border (its resize handle) from
    -- looking like the pointer is outside the window.
    local margin = 16
    if pos.x >= at.x - margin and pos.x < at.x + size.x + margin
      and pos.y >= at.y - margin and pos.y < at.y + size.y + margin then return end

    newly_opened[address] = nil
    hl.dispatch(hl.dsp.cursor.move({
      x = math.floor(at.x + size.x / 2),
      y = math.floor(at.y + size.y / 2),
    }))
  end, { type = "oneshot", timeout = 80 })
end)

if hl.plugin and hl.plugin.hyprbars then
  hl.window_rule({
    name = "disable-floating-titlebars",
    match = {
      class = ".*",
    },
    ["hyprbars:no_bar"] = true,
  })
end

