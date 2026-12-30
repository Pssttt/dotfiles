# Dotfiles

Personal config files managed with Stow.

## Setup

For an Omarchy desktop, use [Restore on Omarchy](#restore-on-omarchy) below. For individual Stow packages, clone this branch and run the setup script.

```bash
git clone --branch mac-omarchy https://github.com/Pssttt/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh
```

The script will list available packages and let you install them by number,
multiple numbers, or all at once. Enter 0 to exit.

## Packages (for now)

- aerospace - Window manager
- fastfetch
- fish - Shell config
- gitconfig - Git settings
- lazygit
- nvim - Neovim config
- omarchy - Hyprland config, AeroSpace-style workspaces and bar widget (Linux)
- sketchybar - Menu bar
- spotify-player
- wezterm - Terminal
- zsh - Shell config

## Omarchy package (Linux)

The `omarchy` package ports the AeroSpace workspace layout to Omarchy/Hyprland:

- `~/.config/hypr/workspaces.lua` - named workspaces (`T` terminal, `B` browser,
  `C` code, `D` Discord, `M` music, `N` notes) and numbered slots `1`-`3`, with
  window rules that open each app on its workspace.
- `~/.config/hypr/hyprland.lua` - Omarchy defaults plus `require("hypr.workspaces")`.
- `~/.config/hypr/looknfeel.lua` - cursor warps to the focused window on
  keyboard-driven focus changes and newly opened windows, but not on mouse
  focus, floating-window resizing, or bar/dock/menu clicks.
- `~/.config/default/hypr/monitor-workspaces.lua` - local compatibility override
  so Omarchy's per-monitor numbered workspace logic leaves named workspaces alone.
- `~/.config/omarchy/plugins/psst.workspaces/` - bar widget cloned from
  `omarchy.workspaces`, showing the nine AeroSpace workspaces with the same icons
  as the sketchybar config.
- `~/.config/omarchy/shell.json` - bar layout that uses `psst.workspaces`.

Keybindings:

- `Alt + <key>` switches to a workspace (`1 2 3 B C D M N T`)
- `Alt + Shift + <key>` moves the focused window there
- `Alt + Tab` flips back and forth between the two last workspaces
  (`Alt + Shift + Tab` still cycles windows)
- `Super + Shift + 4` copies a screenshot. Drag a region or click a window.
- `Super + Ctrl + Alt + C` saves and copies the screenshot.
- `Super + Shift + 5` copies recognized text from a region using Tesseract.

## Restore on Omarchy

Start with an installed Omarchy desktop using Hyprland Lua and the stock
`omarchy-nvim` configuration. Clone the branch as shown above, skip
`setup.sh` for this restore, and work from the repository root.
The desktop files include US/Myanmar input, touchpad settings, Zsh as the
session shell, Foot's native terminal type, the bar widgets and desktop shortcuts.
The Neovim overlay adds the Linux keymaps and plugin lockfile to Omarchy's
defaults. The separate `nvim` Stow package is an alternative configuration.

Preview the files first. The following Bash commands copy regular files so
later shell settings and location changes stay outside the public checkout.

```bash
git ls-files omarchy .overlays/omarchy
```

On a fresh install, back up the files being replaced and install the copies.
If a target directory is already managed by Stow, unstow that package first.
Keep Omarchy's other files, including its monitor and autostart configuration.

```bash
(
  set -eu
  backup=$(mktemp -d "$HOME/omarchy-backup.XXXXXXXX")
  echo "Backup directory is $backup"
  git ls-files -z omarchy .overlays/omarchy |
    while IFS= read -r -d '' src; do
      rel=${src#*omarchy/}
      dest="$HOME/$rel"
      if [[ -e "$dest" || -L "$dest" ]]; then
        mkdir -p "$backup/$(dirname "$rel")"
        cp -a -- "$dest" "$backup/$rel"
      fi
      mkdir -p "$(dirname "$dest")"
      cp --remove-destination -- "$src" "$dest"
    done
)
```

Check the configuration before reloading. If there are errors, review the
reported files against the backup first.

```bash
foot --check-config
Hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua"
hyprctl reload
hyprctl configerrors
```

Open a new Foot terminal. Set weather location and world-clock cities locally.
Install the apps you use separately, including Vesktop, Zsh, Codex and
Superwhisper. The OWE hook only acts when its daemon is running.
The optional Stremio Enhanced updater runs manually with
`~/.local/bin/stremio-server-update`. It requires Python 3.11+, curl and an
existing Stremio Enhanced installation.

The restore also copies five custom PNG wallpapers into
`~/.config/omarchy/backgrounds/catppuccin/`. Select Catppuccin in the theme
menu to include them alongside the stock wallpapers. Run `omarchy theme bg next`
to cycle manually.

To enable the optional 15-minute wallpaper rotation, run

```bash
systemctl --user daemon-reload
systemctl --user enable --now omarchy-bg-cycle.timer
```

## How it works

Each directory contains config files organized in subdirectories (e.g., `.config/nvim`).
Stow symlinks them to your home directory without copying files.

## Updating packages

Stowed files update through their symlinks. For copied Omarchy files, review
changes before syncing them back. Keep local locations, account details,
credentials and machine identifiers out of commits.

## Obsidian vault settings

The optional `.overlays/obsidian` directory contains the Vim mappings, hotkeys,
editor settings, Mocha CSS snippet and local Leader Hints plugin. The Omarchy
bindings launch Obsidian with Super+Shift+O and Omawrite with Super+Shift+W.
Both use the Notes workspace (Alt+N).

To restore, create a fresh vault, install AnuPpuccin and enable Vimrc Support
from Obsidian's community plugins. Close Obsidian and run the following from
the repository root. Use a fresh vault because this replaces the listed
settings, including the enabled community plugin list.

```bash
vault="$HOME/Documents/Obsidian Vault"
cp -R .overlays/obsidian/. "$vault/"
```

Reopen the vault and check that Vimrc Support and Leader Hints are enabled.
Press Space in Normal mode and pause for 120 ms. Press y then l to copy a note URL.
The delay is set by `DELAY_MS` in the plugin's `main.js`.
Keep notes, templates, workspace state and third-party downloads outside this
backup. Restore the Templates folder separately if you use it.
