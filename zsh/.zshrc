# Omarchy environment (POSIX-compatible bootstrap + shared defaults)
[[ -r /usr/share/omarchy/default/bash/env-bootstrap ]] && . /usr/share/omarchy/default/bash/env-bootstrap
[[ -r ${OMARCHY_PATH:-/usr/share/omarchy}/default/bash/envs ]] && . "$OMARCHY_PATH/default/bash/envs"
[[ -r ${OMARCHY_PATH:-/usr/share/omarchy}/default/bash/aliases ]] && . "$OMARCHY_PATH/default/bash/aliases"

# Fish-like auto-saving aliases: `alias foo='bar'` at the prompt persists to
# ~/.zsh_aliases automatically (no manual editing of ~/.zshrc needed).
# Writes go through a temp file + `cat >` so a stowed symlink is preserved
# and the delete step works with both GNU and BSD sed.
ZSH_ALIASES_FILE="${ZDOTDIR:-$HOME}/.zsh_aliases"
: >> "$ZSH_ALIASES_FILE"
_zsh_alias_delete() {
  local name tmp
  for name in "$@"; do
    [[ $name =~ ^[a-zA-Z0-9_.-]+$ ]] || continue
    tmp=$(mktemp "${ZSH_ALIASES_FILE}.XXXXXX") || continue
    if sed "/^alias ${name}=/d" "$ZSH_ALIASES_FILE" > "$tmp"; then
      cat "$tmp" > "$ZSH_ALIASES_FILE"
    fi
    rm -f "$tmp"
  done
}
_zsh_alias_file() {
  local def name
  for def in "$@"; do
    [[ $def == *=* ]] || continue
    name=${def%%=*}
    [[ $name =~ ^[a-zA-Z0-9_.-]+$ ]] || continue
    _zsh_alias_delete "$name"
    printf 'alias %s=%q\n' "$name" "${def#*=}" >> "$ZSH_ALIASES_FILE"
  done
}
_zsh_unalias_file() {
  local name
  for name in "$@"; do
    if [[ $name == -a ]]; then
      : > "$ZSH_ALIASES_FILE"
    else
      _zsh_alias_delete "$name"
    fi
  done
}
alias() {
  builtin alias "$@" || return
  if (( _ZSH_READY )) && [[ -o interactive && ${#funcstack} -le 1 ]]; then
    _zsh_alias_file "$@"
  fi
}
unalias() {
  builtin unalias "$@" || return
  if (( _ZSH_READY )) && [[ -o interactive && ${#funcstack} -le 1 ]]; then
    _zsh_unalias_file "$@"
  fi
}
source "$ZSH_ALIASES_FILE"

# Mac muscle-memory aliases (from your fish config)
alias g='git'
alias lg='lazygit'
alias v='nvim'
alias la='eza -A --icons=auto'
alias ll='eza -l --icons=auto'
alias lla='eza -l -A --icons=auto'

# macOS PATH additions from the old Mac ~/.zshrc (no-op anywhere else)
if [[ -d /opt/homebrew/bin ]]; then
  export PATH="/opt/homebrew/bin:$PATH"
  export PATH="$HOME/.local/bin:$PATH"   # Antigravity CLI installer line
  [[ -d $HOME/development/flutter/bin ]] && export PATH="$PATH:$HOME/development/flutter/bin"
  [[ -d $HOME/.spicetify ]] && export PATH="$PATH:$HOME/.spicetify"
  [[ -d /usr/local/share/npm/bin ]] && export PATH="$PATH:/usr/local/share/npm/bin"
  [[ -z ${EDITOR:-} ]] && command -v nvim >/dev/null && export EDITOR="$(command -v nvim)"
fi

# History
HISTFILE=$HOME/.zsh_history
HISTSIZE=32768
SAVEHIST=32768
setopt HIST_IGNORE_ALL_DUPS INC_APPEND_HISTORY SHARE_HISTORY EXTENDED_HISTORY

# Completion on Tab only (no live list while typing; ghost text is autosuggestions)
fpath=(/usr/share/zsh/site-functions $fpath)
autoload -Uz compinit && compinit -i
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' completer _expand _complete _ignored

# fzf keybindings (Ctrl-R history, Ctrl-T files, Alt-C cd) + ** completion
[[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
[[ -r /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
(( $+widgets[fzf-history-widget] )) && bindkey '^R' fzf-history-widget

# zoxide smart cd (unalias Omarchy's cd=zd so zoxide's function + completion wins)
if command -v zoxide >/dev/null; then
  unalias cd 2>/dev/null
  eval "$(zoxide init zsh --cmd cd)"
fi

# Yazi file manager with cd-on-exit
y() {
  local tmp="$(mktemp -t yazi-cwd.XXXXXX)"
  yazi "$@" --cwd-file="$tmp"
  local cwd
  cwd="$(cat -- "$tmp")"
  if [[ -n $cwd && $cwd != "$PWD" ]]; then
    cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# Prompt
command -v starship >/dev/null && eval "$(starship init zsh)"

# Fish-like editing: ghost suggestions, substring history, live syntax colors
# (syntax-highlighting must be sourced last)
if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
  (( $+widgets[autosuggest-accept] )) && bindkey '^F' autosuggest-accept
fi
if [[ -r /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
fi
[[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Only now allow prompt-typed aliases to auto-save (not startup config)
_ZSH_READY=1
