# Omarchy-style directory tab names, without replacing manually chosen names.
# Run asynchronously before prompts so Herdr socket requests do not delay typing.
if [[ -n $HERDR_TAB_ID ]] && (( $+commands[herdr] && $+commands[jq] )); then
  autoload -Uz add-zsh-hook
  zmodload zsh/system

  _herdr_tab_state="${XDG_STATE_HOME:-$HOME/.local/state}/herdr/dotfiles/tabs/$HERDR_TAB_ID"

  _herdr_tab_name() {
    local rc=$?
    if [[ $PWD != "${_herdr_tab_dir:-}" ]]; then
      local name=${PWD:t}
      local seq="$$:$(( ${_herdr_tab_seq:-0} + 1 ))"
      _herdr_tab_seq=$(( ${_herdr_tab_seq:-0} + 1 ))

      if mkdir -p "${_herdr_tab_state:h}" && printf '%s\n' "$seq" >|"${_herdr_tab_state}.seq"; then
        _herdr_tab_dir=$PWD
        (
          local lock_fd label previous latest
          # zsh's flock builtin works on macOS; serialize all panes in this tab.
          : >>"${_herdr_tab_state}.lock" || exit 0
          zsystem flock -t 2 -f lock_fd "${_herdr_tab_state}.lock" || exit 0
          latest=$(<"${_herdr_tab_state}.seq")
          [[ $latest == "$seq" ]] || exit 0

          label=$(herdr tab get "$HERDR_TAB_ID" | jq -er '.result.tab.label') || exit 0
          [[ -f $_herdr_tab_state ]] && previous=$(<"$_herdr_tab_state")
          # Only numeric default labels or our previous automatic name are ours.
          if [[ $label == <-> || ( -n $previous && $label == "$previous" ) ]]; then
            latest=$(<"${_herdr_tab_state}.seq")
            [[ $latest == "$seq" ]] || exit 0
            name=${name:-/}
            if herdr tab rename "$HERDR_TAB_ID" "$name"; then
              printf '%s\n' "$name" >|"$_herdr_tab_state"
            fi
          fi
        ) </dev/null >/dev/null 2>&1 &!
      fi
    fi
    return "$rc"
  }

  add-zsh-hook precmd _herdr_tab_name
fi
