# Source this in ~/.zshrc: source ~/.tat/tat.zsh

if [[ -n "$ZSH_VERSION" ]]; then
  autoload -Uz add-zsh-hook
  
  tat_preexec() {
    [[ -n "$TAT_DISABLE" ]] && return
    printf '{"event":"preexec","cmd":%q,"cwd":%q,"ts":%q}\n' \
      "$1" "$PWD" "$(date -Iseconds)" | tat record >/dev/null 2>&1
    export TAT_LAST_START_TS=$(date +%s%3N)
  }
  
  tat_precmd() {
    [[ -n "$TAT_DISABLE" ]] && return
    local ec=$?
    local now=$(date +%s%3N)
    local dur=$(( now - ${TAT_LAST_START_TS:-now} ))
    printf '{"event":"postexec","cmd":%q,"cwd":%q,"ts":%q,"exit":%d,"duration_ms":%d}\n' \
      "$TAT_LAST_CMD" "$PWD" "$(date -Iseconds)" "$ec" "$dur" | tat record >/dev/null 2>&1
  }
  
  # Store the last command for use in precmd
  tat_store_cmd() {
    export TAT_LAST_CMD="$1"
  }
  
  add-zsh-hook preexec tat_store_cmd
  add-zsh-hook preexec tat_preexec
  add-zsh-hook precmd tat_precmd
fi