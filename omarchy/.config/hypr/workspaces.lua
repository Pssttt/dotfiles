-- AeroSpace-style workspaces, mirrored from dotfiles aerospace/.aerospace.toml.
--
-- Named workspaces (T, B, C, D, M, N) are Hyprland named workspaces; the
-- numbered ones (1, 2, 3) use Omarchy's per-monitor slots. A new window opens
-- on the workspace its app belongs to, and:
--   Alt + <key>         switch to that workspace
--   Alt + Shift + <key> move the focused window there
--   Alt + Tab           jump back and forth between the two last workspaces
-- (AeroSpace's workspace-back-and-forth). Alt+Shift+Tab stays Omarchy's
-- previous-window key, and Super+Tab / Super+Ctrl+Tab still cycle workspaces.

-- Window class patterns (Hyprland matches the whole class, hence the anchors).
local apps = {
  ["1"] = [[^(steam|Steam|steamwebhelper|1[Pp]assword|com\.onepassword\.OnePassword)$]],
  -- Applied after B so the Teams web app overrides the general chrome-.* rule.
  ["2"] = [[^(teams|Microsoft Teams|teams-for-linux|chrome-teams\.cloud\.microsoft__-.*|zoom|Zoom|zoom-client|us\.zoom\.Zoom)$]],
  ["3"] = [[^(postman|Postman|docker-desktop|Docker Desktop|jetbrains-datagrip|datagrip|DataGrip)$]],
  B = [[^((google-)?[cC]hrom(e|ium)(-browser|-stable|-beta|-unstable)?|[bB]rave(-browser)?(-beta|-nightly)?|[mM]icrosoft-edge(-stable)?|Vivaldi-stable|helium|chrome-.*|[fF]irefox(-esr|-developer-edition)?|zen|zen-browser|librewolf|floorp|waterfox|org\.mozilla\.firefox)$]],
  C = [[^(code|code-insiders|code-url-handler|codium|VSCodium|zed|dev\.zed\.Zed|android-studio|jetbrains-(idea|pycharm|webstorm|clion|goland|rider|studio|rustrover|fleet)|pycharm.*|trae|Trae|cursor|Cursor)$]],
  D = [[^(vesktop|[Dd]iscord|discord-canary|WebCord|com\.discordapp\.Discord)$]],
  M = [[^(spotify|Spotify|spotify-client|org\.spotify\.Spotify)$]],
  N = [[^((md\.obsidian\.)?[Oo]bsidian|omawrite|Omawrite|org\.gnome\.Notes|Notes)$]],
  -- org.omarchy.* terminal apps include the coding agents (codex, opencode,
  -- claude, pi, ...) launched via omarchy-agent; only org.omarchy.about is GUI.
  -- No lookahead: Hyprland's regex engine rejects (?!...), which silently
  -- kills the whole T pattern, so enumerate the agent harnesses instead.
  T = [[^(Alacritty|kitty|com\.mitchellh\.ghostty|foot|org\.codeberg\.dnkl\.foot|wezterm|org\.omarchy\.(terminal|herdr|agent|agy|claude|codex|copilot|cursor|deepseek|fireworks|grok|minimax|muse|opencode|openrouter|pi|synthetic|zai))$]],
}

local labels = {
  ["1"] = "Secrets",
  ["2"] = "Teams",
  ["3"] = "Database",
  B = "Browser",
  C = "Code",
  D = "Discord",
  M = "Music",
  N = "Notes",
  T = "Terminal",
}

-- Named workspaces. T and B are persistent so the main two always exist; the
-- others are created when an app opens on them or Alt+<key> is pressed.
for _, name in ipairs({ "B", "C", "D", "M", "N", "T" }) do
  local rule = { workspace = "name:" .. name }
  if name == "B" or name == "T" then
    rule.persistent = true
  end
  hl.workspace_rule(rule)

  o.window({ class = apps[name] }, { workspace = "name:" .. name })

  o.bind(
    "ALT + " .. name,
    "Workspace " .. name .. " (" .. labels[name] .. ")",
    hl.dsp.focus({ workspace = "name:" .. name })
  )
  o.bind(
    "ALT + SHIFT + " .. name,
    "Move window to workspace " .. name,
    hl.dsp.window.move({ workspace = "name:" .. name, follow = true })
  )
end

-- Numbered workspaces 1-3 follow Omarchy's per-monitor slot system.
for slot = 1, 3 do
  local key = tostring(slot)
  o.window({ class = apps[key] }, { workspace = key })
  o.bind(
    "ALT + " .. key,
    "Workspace " .. key .. " (" .. labels[key] .. ")",
    o.workspaces.focus(slot)
  )
  o.bind(
    "ALT + SHIFT + " .. key,
    "Move window to workspace " .. key,
    o.workspaces.move_window(slot)
  )
end

-- AeroSpace's Alt+Tab: flip between the two most recently focused workspaces.
-- Rebind replaces Omarchy's Alt+Tab window cycler (the "bring to top" partner
-- bind on the same key goes away with it); Alt+Shift+Tab still cycles windows.
o.rebind(
  "ALT + TAB",
  "Previous workspace (back and forth)",
  hl.dsp.focus({ workspace = "previous" })
)

-- AeroSpace floated these on macOS (Telegram, Finder); keep that here.
o.window(
  { class = [[^(org\.telegram\.desktop|TelegramDesktop|telegram-desktop|telegram)$]] },
  { float = true }
)
o.window(
  { class = [[^(folio|Folio|org\.gnome\.Nautilus|thunar|nemo)$]] },
  { float = true }
)
