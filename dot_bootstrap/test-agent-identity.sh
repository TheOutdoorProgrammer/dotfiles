#!/bin/bash
set -euo pipefail
# shellcheck disable=SC1091
. "$(dirname "$0")/lib.sh"
scratch=$(mktemp -d)
trap 'rm -r "$scratch"' EXIT
export HOME="$scratch"
mkdir -m 700 "$HOME/.ssh"
cd "$HOME/.ssh"

# Starting before Desktop must never fetch the shared identity.
vault_get() { echo "unexpected vault access" >&2; exit 1; }
load_vault_service_account() { echo "unexpected bootstrap" >&2; exit 1; }
printf 'public fixture\n' >id_bitwarden.pub
ensure_agent_identity
test "$(readlink id_signing)" = id_bitwarden.pub
test ! -e id_agent
printf 'signer fixture\n' >id_signer.pub
ensure_agent_identity
test "$(readlink id_signing)" = id_signer.pub
test ! -e id_agent
mv id_signer.pub signer-saved.pub
ensure_agent_identity
test "$(readlink id_signing)" = id_bitwarden.pub

mv id_bitwarden.pub saved.pub
ssh-keygen -q -t ed25519 -N '' -f id_agent
ensure_agent_identity
test "$(readlink id_signing)" = id_agent
mv saved.pub id_bitwarden.pub
ensure_agent_identity
test "$(readlink id_signing)" = id_bitwarden.pub

