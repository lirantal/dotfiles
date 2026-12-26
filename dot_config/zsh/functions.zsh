kimi() {
  export ANTHROPIC_BASE_URL="https://api.moonshot.ai/anthropic"
  export ANTHROPIC_AUTH_TOKEN="$KIMI_API_KEY"
  export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
  export DISABLE_TELEMETRY=1
  claude "$@"
}

# Browse with Yazi and keep its final directory when it exits.
y() {
  local cwd_file cwd=""
  cwd_file=$(command mktemp -t yazi-cwd.XXXXXX) || return

  {
    command yazi --cwd-file="$cwd_file" "$@" || return $?
    IFS= read -r -d '' cwd < "$cwd_file" || true
    if [[ -n "$cwd" && "$cwd" != "$PWD" && -d "$cwd" ]]; then
      builtin cd -- "$cwd"
    fi
  } always {
    command rm -f -- "$cwd_file"
  }
}
