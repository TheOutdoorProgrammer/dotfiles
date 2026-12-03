#!/bin/bash
# Shared by ~/.bootstrap/main.sh (the macOS bootstrap) and the home repo's
# scripts/boot-update.sh for host setup operations.

ensure_go_module_cache() {
  local target="$1" current source_device target_device
  case "$target" in
    /*.noindex) ;;
    *) echo "Go module cache must be an absolute .noindex path" >&2; return 1 ;;
  esac
  if [ -L "$target" ]; then
    echo "Go module cache destination must not be a symlink: $target" >&2
    return 1
  fi
  if [ -n "${GOMODCACHE:-}" ]; then
    echo "unset GOMODCACHE before configuring the persistent Go module cache" >&2
    return 1
  fi
  current=$(go env GOMODCACHE) || return 1
  if [ "$current" = "$target" ]; then
    mkdir -p "$target"
    return $?
  fi
  if [ -L "$current" ]; then
    if [ "$(readlink "$current")" != "$target" ] || [ ! -d "$target" ]; then
      echo "refusing to replace the existing cache symlink: $current" >&2
      return 1
    fi
  elif [ -e "$current" ]; then
    if [ ! -d "$current" ] || [ -e "$target" ]; then
      echo "refusing to merge or overwrite Go module caches: $current and $target" >&2
      return 1
    fi
    mkdir -p "$(dirname "$target")" || return 1
    source_device=$(stat -f %d "$current") || return 1
    target_device=$(stat -f %d "$(dirname "$target")") || return 1
    if [ "$source_device" != "$target_device" ]; then
      echo "Go cache migration requires a rename on the same filesystem" >&2
      return 1
    fi
    mv "$current" "$target" || return 1
    # Old build paths remain valid, including when persisting Go's setting fails.
    if ! ln -s "$target" "$current"; then
      mv "$target" "$current"
      return 1
    fi
  else
    mkdir -p "$target" || return 1
    mkdir -p "$(dirname "$current")" || return 1
    ln -s "$target" "$current" || return 1
  fi
  go env -w GOMODCACHE="$target"
}

load_vault_service_account() {
  local account_file="$HOME/OP.sh"
  if [ ! -s "$account_file" ] || [ ! -f "$account_file" ] ||
    [ -L "$account_file" ] || [ ! -O "$account_file" ] ||
    ! chmod 600 "$account_file"; then
    echo "Set the CLI vault service-account token in a regular, user-owned ~/OP.sh (mode 600)" >&2
    return 1
  fi
  # shellcheck source=/dev/null
  if ! . "$account_file" || [ -z "${OP_SERVICE_ACCOUNT_TOKEN:-}" ]; then
    echo "CLI vault service-account token is missing from ~/OP.sh" >&2
    return 1
  fi
}

# vault_get uses raw op until the first bootstrap has installed joey.
vault_get() {
  if command -v joey >/dev/null 2>&1; then
    joey vault get "$1"
  else
    (
      set -o pipefail
      op item get "$1" --vault CLI --fields data --reveal --format json |
        jq -er '.value | select(type == "string" and length > 0)'
    )
  fi
}

# ensure_agent_identity points ~/.ssh/id_signing at the key this host can use:
# the YubiKey's PIV key when its agent socket exists, otherwise the shared
# agent key, fetched from the vault the first time (home repo ADR 0005).
ensure_agent_identity() {
  local ssh_dir="$HOME/.ssh" target tmp public stored
  mkdir -p "$ssh_dir" && chmod 700 "$ssh_dir" || return 1
  if [ -S "$ssh_dir/agent.sock" ]; then
    target="id_piv_auth.pub"
  else
    target="id_agent"
    if [ ! -s "$ssh_dir/id_agent" ]; then
      if [ -z "${OP_SERVICE_ACCOUNT_TOKEN:-}" ]; then
        load_vault_service_account || return 1
      fi
      tmp=$(mktemp "$ssh_dir/.id_agent.XXXXXX") || return 1
      if ! vault_get "Agent SSH key" >"$tmp" ||
        ! public=$(ssh-keygen -y -P '' -f "$tmp") ||
        ! mv -f "$tmp" "$ssh_dir/id_agent"; then
        rm -f "$tmp"
        echo "could not fetch the agent SSH key from the vault" >&2
        return 1
      fi
      echo "installed ~/.ssh/id_agent from the vault"
    fi
    public="${public:-$(ssh-keygen -y -P '' -f "$ssh_dir/id_agent")}" || return 1
    if [ -s "$ssh_dir/id_agent.pub" ]; then
      stored="$(awk 'NR == 1 {print $1, $2}' "$ssh_dir/id_agent.pub")"
      if [ "$stored" != "$(awk '{print $1, $2}' <<<"$public")" ]; then
        echo "existing ~/.ssh/id_agent.pub does not match the agent identity" >&2
        return 1
      fi
    else
      tmp=$(mktemp "$ssh_dir/.id_agent.pub.XXXXXX") || return 1
      if ! printf '%s\n' "$public" >"$tmp" || ! chmod 644 "$tmp" ||
        ! mv -f "$tmp" "$ssh_dir/id_agent.pub"; then
        rm -f "$tmp"
        return 1
      fi
    fi
  fi
  if [ ! -s "$ssh_dir/$target" ]; then
    echo "SSH signing identity is missing at $ssh_dir/$target" >&2
    return 1
  fi
  if [ -e "$ssh_dir/id_signing" ] && [ ! -L "$ssh_dir/id_signing" ]; then
    echo "refusing to overwrite the existing ~/.ssh/id_signing file" >&2
    return 1
  fi
  if [ "$(readlink "$ssh_dir/id_signing" 2>/dev/null)" != "$target" ]; then
    ln -sfn "$target" "$ssh_dir/id_signing" && echo "$ssh_dir/id_signing -> $target"
  fi
}
