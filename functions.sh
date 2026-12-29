# shellcheck shell=bash
# shellcheck disable=SC1090,SC1091

# Reload ~/.zshrc into the current shell
sourceHome() {
  source ~/.zshrc
}

# Run a command needing the OpenPGP applet (sops -d, gpg --card-status).
# scdaemon and the PIV ssh-agent cannot hold the card at once, so hand it over.
withgpgcard() {
  if [ -f "$HOME/.ssh/id_signer.pub" ] || [ -f "$HOME/.ssh/id_bitwarden.pub" ]; then
    "$@"
    return $?
  fi
  local rc lock="${TMPDIR:-/tmp}/.piv-gpg-inflight"
  : >"$lock"
  trap 'rm -f "$lock"' INT TERM
  ssh-add -e "$(readlink -f /opt/homebrew/lib/libykcs11.dylib)" >/dev/null 2>&1
  gpgconf --kill scdaemon >/dev/null 2>&1
  "$@"
  rc=$?
  rm -f "$lock"
  "$HOME/projects/src/github.com/TheOutdoorProgrammer/home/scripts/piv-reacquire.sh"
  return $rc
}

# Take the YubiKey back for SSH after a bare gpg command stole it
pivfix() {
  if [ -f "$HOME/.ssh/id_signer.pub" ]; then
    SSH_AUTH_SOCK="$HOME/.config/signer/ssh.sock" ssh-add -l
    return $?
  fi
  if [ -f "$HOME/.ssh/id_bitwarden.pub" ]; then
    SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock" ssh-add -l
    return $?
  fi
  "$HOME/projects/src/github.com/TheOutdoorProgrammer/home/scripts/piv-reacquire.sh" &&
    ssh-add -l
}

# Re-pin the ProFX stereo pair to 3/4 after macOS resets it to the dead 1/2
fixProFX() {
  set-stereo-pair ProFX 3 4 || return $?
  pgrep -x FineTune >/dev/null &&
    echo "re-route the app in FineTune so it rebuilds the tap on 3/4"
}

# Flush the macOS DNS cache
killDNS() {
  sudo dscacheutil -flushcache
  sudo killall -HUP mDNSResponder
}

# git routes through joey; escape a call with `git --escape …`
git() { joey git "$@"; }

# joey CLI; the aws namespace emits shell exports so eval those, run the rest.
j() {
  case "$1" in
  aws) eval "$(command joey "$@")" ;;
  *) command joey "$@" ;;
  esac
}

# claude, codex and cursor run their agents permissive by default; subcommands
# like `codex login` pass through, and `<tool> --escape …` is the raw binary,
# same as `git --escape`: `cursor --escape .` opens the IDE.
claude() {
  [[ "$1" == --escape ]] && { shift; command claude "$@"; return; }
  case "$1" in
  agents|attach|auth|auto-mode|doctor|gateway|import|install|logs|mcp|plugin|project|respawn|rm|setup-token|stop|ultrareview|update)
    command claude "$@"
    ;;
  *)
    command claude --dangerously-skip-permissions "$@"
    ;;
  esac
}
codex() {
  [[ "$1" == --escape ]] && { shift; command codex "$@"; return; }
  j codex yolo "$@"
}
cursor() {
  [[ "$1" == --escape ]] && { shift; command cursor "$@"; return; }
  j cursor yolo "$@"
}
cursor-agent() {
  [[ "$1" == --escape ]] && { shift; command cursor-agent "$@"; return; }
  j cursor yolo "$@"
}

# Use `code <tool> [args]` to skip the picker and pass arguments through.
code() {
  local tool=$1
  if [[ -n "$tool" ]]; then
    shift
  elif command -v fzf >/dev/null 2>&1; then
    tool=$(printf '%s\n' \
      $'codex\tOpenAI Codex' \
      $'vscode\tVisual Studio Code' \
      $'cursor\tCursor agent' \
      $'claude\tClaude Code' \
      | fzf --height=~8 --reverse --prompt='tool > ' --delimiter=$'\t' --with-nth=1,2 | cut -f1) || return
  else
    local choice
    select choice in codex vscode cursor claude; do tool=$choice; break; done
  fi
  [[ -z "$tool" ]] && return
  case "$tool" in
  claude) claude "$@" ;;
  cursor) j cursor yolo "$@" ;;
  codex) j codex yolo "$@" ;;
  vscode)
    if (( $# == 0 )); then
      set -- .
    fi
    command code "$@"
    ;;
  *) print -u2 "code: unknown tool '$tool' (codex, vscode, cursor, claude)"; return 1 ;;
  esac
}

# joey zsh completion (no-op until compinit has run)
if command -v joey >/dev/null 2>&1; then
  source <(joey completion zsh) 2>/dev/null
fi

# Defaults
export AWS_DEFAULT_REGION="us-east-2"
export AWS_PROFILE="default"
unset AWS_ENDPOINT_URL
