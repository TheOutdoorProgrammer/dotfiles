# Joeys Dotfiles

## Installation

1. Install Homebrew - brew.sh
2. Install Yadm `brew install yadm`
3. Clone the dotfiles with `yadm clone git@github.com:TheOutdoorProgrammer/dotfiles.git`
4. Install GPG keys off your yubikey `gpg --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys 0xFAFA8E62C123F240`
5. Add your public key off your yubikey for SSH (make sure yubikey is plugged in) `ssh-add -L > ~/.ssh/id_rsa_yubikey.pub`
6. If not asked, run bootstrap `yadm bootstrap`

## mini-1 recovery archive

yadm's built-in encryption uses GPG or OpenSSL. `yadm recovery` manages a separate age archive at `~/.local/share/yadm/mini-1.age`.
The archive holds machine-local configuration and credentials required to restore mini-1. Keep the age identity in 1Password.

Run `yadm recovery pack` on mini-1 to refresh the ciphertext. After a fresh clone, install `age`, recover the matching identity, and restore into a private empty directory:

```sh
restore_dir="$(mktemp -d "${TMPDIR:-/tmp}/mini-1-restore.XXXXXX")"
bash "$HOME/.config/yadm/recovery.sh" restore /path/to/age-identity "$restore_dir"
```

Bootstrap registers the `yadm recovery` alias. Set `YADM_RECOVERY_ARCHIVE` to restore from a verified off-host copy. Review the restored files and merge them into their original paths before starting the services. Remove the temporary directory and any temporary identity when finished.

Restore Git-tracked dotfiles with local yadm and its canonical origin. For a clean rebuild, move conflicting dotfiles aside and clone with `yadm clone --no-bootstrap --no-recurse-submodules git@github.com:TheOutdoorProgrammer/dotfiles.git`. This fetches the commits published to the origin. Local-only commits remain in the original yadm checkout.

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
