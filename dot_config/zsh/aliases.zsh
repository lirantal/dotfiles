alias npm=npq-hero
alias wtf3000="lsof -i tcp:3000"

# fzf key bindings loaded from ~/.fzf.zsh:
#   Ctrl-T: fuzzy-find files/directories and insert the selection into the command line.
#   Alt-C: fuzzy-find directories and cd into the selected directory.
# eza reads file names from stdin when it gets no path and stdin is not a TTY
# (scripts, pipes, agent shells), which makes a bare `ls` print nothing or hang.
# These wrappers add "." when no path is given.
unalias ls ll 2>/dev/null
ls() {
  local a has_path=0
  for a in "$@"; do [[ $a != -* ]] && { has_path=1; break; }; done
  (( has_path )) || set -- "$@" .
  eza --icons -lah --git --group-directories-first "$@"
}
ll() {
  local a has_path=0
  for a in "$@"; do [[ $a != -* ]] && { has_path=1; break; }; done
  (( has_path )) || set -- "$@" .
  eza -lh --icons --grid "$@"
}
alias cat=bat
