#!/bin/bash
set -euo pipefail
umask 077

archive="${YADM_RECOVERY_ARCHIVE:-$HOME/.local/share/yadm/mini-1.age}"
recipient="age19azeh54237seqqppv3ss4l97svg2rplkfu68v69ww5edt9ktx5ksv0dght"

case "${1:-}" in
  pack)
    if [[ $# != 1 || "$(hostname -s)" != mini-1 ]]; then
      echo "Pack the recovery archive on mini-1." >&2
      exit 2
    fi
    cd "$HOME"
    required=(
      .kube/config
      .paseo/config.json
      .paseo/daemon-keypair.json
      .paseo/local-credential
      .paseo/server-id
      .codex/config.toml
    )
    optional=(
      .kube/talos-home
      .talos/config
      .talos/recovery
      .docker/config.json
      .docker/buildx/.buildNodeID
      .docker/buildx/current
      .docker/buildx/instances
      .paseo/cli-client-id
      .paseo/push-tokens.json
      .paseo/agents
      .paseo/projects
      .paseo/schedules
      .paseo/paseo-review/control.json
      .codex/helpers
      .codex/memories
      .codex/rules
      .codex/app-server-daemon/settings.json
      .claude.json
      .claude/mcp-servers.json
      .claude/settings.json
      .claude/settings.local.json
      .config/mcporter/config.json
      .mcporter/mcporter.json
      .config/ollie-hooks/config.toml
      .config/ollie-hooks/trust.toml
      .config/paseo-review/otel-headers.json
      .config/git/ignore
      .ssh/authorized_keys
      .ssh/known_hosts
      "Library/Application Support/trailwire/config.json"
    )
    for path in "${required[@]}"; do
      if [[ ! -s "$path" ]]; then
        printf 'Missing required recovery file %s\n' "$path" >&2
        exit 1
      fi
    done
    paths=("${required[@]}")
    for path in "${optional[@]}"; do
      [[ ! -e "$path" ]] || paths+=("$path")
    done
    if [[ -n "$(find "${paths[@]}" ! -type f ! -type d -print -quit)" ]]; then
      echo "Recovery inputs must contain only regular files and directories." >&2
      exit 1
    fi

    mkdir -p "$(dirname "$archive")"
    pending="$(mktemp "$archive.XXXXXX")"
    trap 'rm -f "$pending"' EXIT
    COPYFILE_DISABLE=1 tar -cf - "${paths[@]}" | age -r "$recipient" -o "$pending"
    mv -f "$pending" "$archive"
    ;;
  restore)
    if [[ $# != 3 || ! -d "$3" ]]; then
      echo "Usage: yadm recovery restore IDENTITY EXISTING_EMPTY_DIRECTORY" >&2
      exit 2
    fi
    if [[ -n "$(find "$3" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
      echo "Use an empty destination and merge reviewed files into your home directory." >&2
      exit 1
    fi
    age -d -i "$2" "$archive" | tar -tf - >/dev/null
    age -d -i "$2" "$archive" | tar -xpkf - -C "$3"
    ;;
  *)
    echo "Usage: yadm recovery pack | yadm recovery restore IDENTITY EXISTING_EMPTY_DIRECTORY" >&2
    exit 2
    ;;
esac
