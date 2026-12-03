#!/bin/bash
set -euo pipefail
umask 077

git_config="$HOME/.gitconfig"
personal_config="$HOME/.config/git/personal-hooks.local"
default_hooks="$(command git config --file "$git_config" --path --get core.hooksPath)"

if [[ -d "$default_hooks" ]]; then
  if [[ -f "$personal_config" ]] && command git config --file "$personal_config" --get core.hooksPath >/dev/null; then
    command git config --file "$personal_config" --unset core.hooksPath
  fi
else
  command git config --file "$personal_config" core.hooksPath "$HOME/.config/git/hooks"
fi
