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

-- AeroSpace window-lazy-center, including newly focused apps.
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

    local at, size = active.at, active.size
    if size.x <= 0 or size.y <= 0 then return end
    if pos.x >= at.x and pos.x < at.x + size.x
      and pos.y >= at.y and pos.y < at.y + size.y then return end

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

