# Dotfiles

Personal config files managed with Stow.

## Setup

Clone this repo and run the setup script.

```bash
git clone https://github.com/Pssttt/dotfiles.git ~/dotfiles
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
- `~/.config/hypr/looknfeel.lua` - cursor warps to the focused window on workspace,
  monitor, and special-workspace switches.
- `~/.config/omarchy/plugins/psst.workspaces/` - bar widget cloned from
  `omarchy.workspaces`, showing the nine AeroSpace workspaces with the same icons
  as the sketchybar config.
- `~/.config/omarchy/shell.json` - bar layout that uses `psst.workspaces`.

Keybindings:

- `Alt + <key>` switches to a workspace (`1 2 3 B C D M N T`)
- `Alt + Shift + <key>` moves the focused window there
- `Alt + Tab` flips back and forth between the two last workspaces
  (`Alt + Shift + Tab` still cycles windows)

## How it works

Each directory contains config files organized in subdirectories (e.g., `.config/nvim`).
Stow symlinks them to your home directory without copying files.

## Updating packages

Since configs are symlinked, any changes made are instantly reflected in both locations.
