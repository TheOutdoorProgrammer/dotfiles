# Joeys Dotfiles

## Installation

1. Install Homebrew, then run `brew install yadm`.
2. On a fresh Mac, clone the public repository over HTTPS before configuring SSH. Move any conflicting dotfiles aside first.

   ```sh
   yadm clone --no-bootstrap --no-recurse-submodules https://github.com/TheOutdoorProgrammer/dotfiles.git
   yadm remote set-url origin git@github.com:TheOutdoorProgrammer/dotfiles.git
   ```

3. Restore the CLI vault service account in a private `~/OP.sh`. When rebuilding mini-1, restore its hostname and encrypted configuration before running bootstrap. The Brewfile selects the headless Docker tools using the short hostname `mini-1`.
4. Run `yadm bootstrap`. It installs the vault-backed SSH identity on headless Macs. If using a configured YubiKey agent, have its SSH public files available first.

For browser-based plan or code review, install the [Plannotator CLI](https://plannotator.ai/inbox/). Use the installer’s `--minimal` option when restoring existing agent configuration. It installs `~/.local/bin/plannotator` and leaves existing settings and hooks alone. Check `~/.local/bin/plannotator --version` before opening a review.

On mini-1, restore the [standalone Codex CLI](https://learn.chatgpt.com/docs/codex/cli) before enabling Paseo or restoring the remote-control LaunchAgent. Those services use `~/.local/bin/codex`. Check `~/.local/bin/codex --version`.

## mini-1 recovery archive

yadm's built-in encryption uses GPG or OpenSSL. `yadm recovery` manages a separate age archive at `~/.local/share/yadm/mini-1.age`.
The archive holds machine-local configuration and credentials required to restore mini-1. Keep the age identity in 1Password.

Run `yadm recovery pack` on mini-1 to refresh the ciphertext. After a fresh clone, install `age`, recover the matching identity, and restore into a private empty directory:

```sh
restore_dir="$(mktemp -d "${TMPDIR:-/tmp}/mini-1-restore.XXXXXX")"
bash "$HOME/.config/yadm/recovery.sh" restore /path/to/age-identity "$restore_dir"
```

Bootstrap registers the `yadm recovery` alias. Set `YADM_RECOVERY_ARCHIVE` to restore from a verified off-host copy. Review the restored files and merge them into their original paths before starting the services. Remove the temporary directory and any temporary identity when finished.

Restore Git-tracked dotfiles with local yadm and its canonical origin using the installation steps above. The origin supplies published commits. Local-only commits remain in the original yadm checkout.

The NAS copy of `mini-1.age` can be extracted before cloning and while changes to the recovery script are unpublished. Install `age` and `op`. Authenticate to 1Password with authorized access to the CLI vault, then set `backup_dir` to the mounted recovery directory.

```zsh
set +x
set -o pipefail
umask 077
restore_dir="$(mktemp -d "${TMPDIR:-/tmp}/mini-1-restore.XXXXXX")"
age -d -i <(op read 'op://CLI/sops-age-identity/data') "$backup_dir/mini-1.age" |
  tar -xpkf - -C "$restore_dir"
```

Restore the encrypted configuration before bootstrapping and starting Paseo, then sign in again to any clients that need an OAuth session.

Bootstrap wires Betterleaks into yadm. When the configured repository-checks hooks directory is absent, bootstrap also enables Betterleaks for personal checkouts under `~/projects/src/github.com/TheOutdoorProgrammer/`. Run `bash ~/.bootstrap/personal-git-hooks.sh` after installing repository-checks to refresh the personal setting.

The recovery archive preserves the private MCP manifest and Claude Code's active user registrations in `~/.claude.json`. Bootstrap registers missing defaults from `~/.claude/mcp-servers.example.json`, whose credentials use environment references or provider sign-in. Claude's setup command takes server configuration as an argument.

## Go module cache

Bootstrap moves the Go module cache into `$HOME/Library/Caches/go-mod.noindex` and persists `GOMODCACHE` with `go env -w`.
The `.noindex` directory keeps Spotlight from indexing downloaded dependencies.
The old cache path becomes a symlink so existing build paths remain valid.

Stop Go builds and language servers before the first migration, and run only one bootstrap at a time.
Unset any exported `GOMODCACHE` first.
Migration refuses to merge existing caches or copy between filesystems, preserving the original cache on those conflicts.
Repeated runs reuse the configured cache.

To apply just this step after updating the dotfiles:

```sh
bash -c 'source "$HOME/.bootstrap/lib.sh"; ensure_go_module_cache "$HOME/Library/Caches/go-mod.noindex"'
```

Run the isolated migration checks with `bash .bootstrap/test-go-module-cache.sh`.
They use a temporary `GOENV` and leave the host's Go configuration unchanged.

## Updating GPG Keys after expiration

See [updating_keys.md](keys/updating_keys.md) in the keys directory.

## Notes

If you have trouble with SSH/GPG, try the following:

- run `gpgfix` this will run a command that will force your yubikey to, basically, restart
- run `gpg --card-status` not sure why but this fixes problems sometimes
