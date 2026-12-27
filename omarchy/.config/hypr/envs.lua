-- Keep the login shell in sync even when the graphical session started
-- before `chsh` (or after a config reload).
hl.env("SHELL", "/usr/bin/zsh")
