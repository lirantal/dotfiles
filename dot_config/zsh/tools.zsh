# Interactive tool integrations.

if [[ ! -t 1 ]]; then
  return
fi

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#f5c2e7,bold"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Load the installed fzf's file and directory bindings. Atuin handles history.
if (( $+commands[fzf] )); then
  FZF_CTRL_R_COMMAND='' source <(fzf --zsh)
fi

eval "$(fnm env --use-on-cd --shell zsh)"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Smart directory jumping.
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# Searchable shell history.
if (( $+commands[atuin] )); then
  eval "$(atuin init zsh)"
fi

eval "$(starship init zsh)"

# Recover input modes left enabled by an interactive terminal application.
# Run only at shell input boundaries, never while a foreground app is running.
autoload -Uz add-zsh-hook add-zle-hook-widget

_lirantal_restore_terminal_input() {
  [[ -o interactive && -t 1 ]] || return 0
  # Disable mouse/focus reports and Kitty keyboard enhancements.
  builtin printf '\e[?1000l\e[?1002l\e[?1003l\e[?1004l\e[?1006l\e[=0u'
  return 0
}

add-zsh-hook precmd _lirantal_restore_terminal_input
add-zle-hook-widget line-init _lirantal_restore_terminal_input

# Keep syntax highlighting near the end so it can wrap widgets defined above.
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
