# Joeys Dotfiles

## Macs still using the old updater

Before the next login or any dotfiles pull on a Mac that still uses yadm, update the private home repository from its clean `main` checkout. The old login updater can otherwise pull the converted source layout into the home directory.

```sh
home_checkout=/path/to/your/private/home/checkout
test "$(command git -C "$home_checkout" branch --show-current)" = main &&
  test -z "$(command git -C "$home_checkout" status --porcelain)" &&
  command git -C "$home_checkout" pull --ff-only &&
  grep -qF 'chezmoi --no-tty source-path' "$home_checkout/scripts/boot-update.sh"
```

If any check fails, review the private checkout before allowing the next login updater run. Do not use `yadm pull` to migrate. Initialize the normal chezmoi source using the installation steps below.

## Before erasing a Mac

- Arrange local console access and confirm you can complete Setup Assistant with an administrator account. Use the original account name when restored files contain absolute home paths. Enable the required Screen Sharing, Remote Management, or Remote Login settings after setup. User LaunchAgents require a login to the matching macOS account.
- Confirm access to the Apple Account, Mac App Store entitlements such as Apple Remote Desktop, the CLI vault, and any separately escrowed supervision identity required by your workflow. Plan to authenticate again to Codex, Claude Code, MCP providers, and remote clients as needed.
- For remote Codex or Paseo, install the [standalone CLI](https://learn.chatgpt.com/docs/codex/cli) after setup and verify `~/.local/bin/codex --version`. Sign in, reinstall any required local Paseo plugins, and restore the user LaunchAgent where needed. Test the remote connection from another device before depending on it.
- For Tdarr, install the macOS node release compatible with the server, confirm the node and HandBrakeCLI executables, and recover any required local plugins. Verify the configured read and write paths and required storage before loading the manually restored system job. Use the same binary paths as the restored job, including any compatibility links it requires.

## Installation

1. On a fresh Mac, check `xcode-select -p`. If Command Line Tools are missing, run `xcode-select --install` and finish the installer first. Install Homebrew, then run `brew install git chezmoi` and `brew install --cask 1password-cli`. The pinned tmux checkouts require Git 2.49 or newer.
2. For a mini-1 rebuild, set the short hostname to `mini-1` before initializing chezmoi. Restore the CLI vault service account in a private `~/OP.sh` before running bootstrap.
3. Use the normal dotfiles checkout as the chezmoi source. On a fresh Mac, initialize from HTTPS before configuring SSH.

   ```sh
   dotfiles_source="$HOME/projects/src/github.com/TheOutdoorProgrammer/dotfiles"
   chezmoi init --source "$dotfiles_source" \
     --promptBool 'Restore the private mini-1 configuration=false' \
     https://github.com/TheOutdoorProgrammer/dotfiles.git
   ```

4. Restore the age identity as described below. On mini-1, also enable its private profile.
5. On an enrolled Signer workstation, verify the client with isolated sockets before installing the public working identity at `~/.ssh/id_signer.pub` and running `chezmoi apply`. This file selects Signer even when the service is offline and disables local GnuPG agent autostart. Other Macs keep their existing PIV or shared headless identity. The Brewfile uses the short hostname to choose the headless Docker tools on mini-1.

Use `chezmoi apply --exclude=scripts` if you want to install files before running setup. To rerun setup after signing in to Claude Code or resolving an incomplete dependency install, run `bash ~/.bootstrap/main.sh`.
Once GitHub SSH is working, use `chezmoi git -- remote set-url origin git@github.com:TheOutdoorProgrammer/dotfiles.git` for SSH pushes.
Sign in to the Mac App Store before installing its Brewfile entries. GUI packages that require local confirmation may need a console session.

Workstation bootstrap builds Platypus 5.5.0 from its pinned upstream source through the local Homebrew formula in `.bootstrap/formula/platypus.rb`. This requires full Xcode. The upstream Homebrew cask is disabled because it fails Gatekeeper; bootstrap does not bypass Gatekeeper. Only the local Platypus formula is trusted. Bootstrap registers `~/Applications/Viking Studio.app` for `viking://` links and opens the selected Studio file in Chrome. It expands `viking://~/` to Joey's user root. Rerun `bash ~/.bootstrap/viking-handler.sh` to rebuild or register the handler. mini-1 skips these GUI tools.

## Working with dotfiles

On macOS, host selection and machine facts use `/bin/hostname` through the shared `hostname` template. Chezmoi's resolver-derived hostname can pick up local DNS or `/etc/hosts` aliases instead of the Mac's identity.

Chezmoi installs the same `dot_codex/private_AGENTS.md` as `~/.codex/AGENTS.md` on every Mac. The source is public. The `private_` prefix sets local file permissions.

`chezmoi source-path` shows the source checkout. Its `dot_` names become hidden files in your home directory, and `.tmpl` files are rendered on apply. Executable, private, and encrypted attributes describe the installed file.

Use `chezmoi add ~/.zshrc` to adopt edits from home, or `chezmoi edit --apply ~/.zshrc` to edit in the source and apply the result. Commit the intended source changes through the normal Git checkout. Use `chezmoi apply` to apply the checked-out revision.
The agent skill and LazyVim lockfiles seed fresh installations. Chezmoi keeps existing copies so local tool updates survive later applies.
The login updater fast-forwards a clean source and applies changes with setup scripts disabled. It leaves local modifications for you to review.

## tmux plugins

Chezmoi creates normal Git checkouts at the revisions in `.chezmoiexternal.toml`. TPM remains active in `.tmux.conf`. The initial checkouts are detached at the pinned commits, so set an upstream before using TPM's update binding. This example attaches one plugin to its upstream default branch while keeping the pinned commit checked out:

```sh
plugin_dir="$HOME/.tmux/plugins/tmux-sensible"
git -C "$plugin_dir" config --replace-all remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git -C "$plugin_dir" fetch origin
git -C "$plugin_dir" remote set-head origin --auto
upstream="$(git -C "$plugin_dir" symbolic-ref --short refs/remotes/origin/HEAD)"
git -C "$plugin_dir" switch -c "${upstream#origin/}"
git -C "$plugin_dir" branch --set-upstream-to="$upstream"
```

If a previous installation left empty plugin placeholder directories, remove just those empty directories with `rmdir` before applying. Keep populated checkouts and local edits.

For browser-based plan or code review, install the [Plannotator CLI](https://plannotator.ai/inbox/). Use the installer’s `--minimal` option when restoring existing agent configuration. It installs `~/.local/bin/plannotator` and leaves existing settings and hooks alone. Check `~/.local/bin/plannotator --version` before opening a review.

## Private configuration

The public source repository stores the shared Codex config template and the mini-1 private profile as individual age-encrypted files. The template renders `~/.codex/config.toml` on every Mac and includes the MintMCP servers only on `Joeys-work-MBP`.
Authenticate to 1Password with authorized access to the CLI vault and recover the existing age identity before applying the dotfiles:

```sh
mkdir -p "$HOME/.config/sops/age"
chmod 700 "$HOME/.config/sops/age"
if [ ! -s "$HOME/.config/sops/age/keys.txt" ]; then
  (umask 077; op read 'op://CLI/sops-age-identity/data' > "$HOME/.config/sops/age/keys.txt")
fi
```

On mini-1, run `chezmoi init --data=false --promptBool 'Restore the private mini-1 configuration=true'` to enable its additional private files. Run `chezmoi apply` after configuring the identity. Sign in again to clients that need an OAuth session.
Use `chezmoi edit ~/.codex/config.toml` to update the encrypted source template and retain its hostname condition. Keep MintMCP registrations inside the work MacBook condition. To add a new secret-bearing file, use `chezmoi add --encrypt PATH` and scope its target in `.chezmoiignore` where needed. Review the staged names and commit only ciphertext. Encrypted entries with `create_` restore absent files while keeping existing runtime configuration.
The mini-1 profile includes Fjord's language-server settings and seeds iTerm2 preferences and selected DaVinci Resolve application preferences. It leaves existing iTerm2 and Resolve preferences in place.
The managed files cover configuration. Applications, native binaries, local databases and pending events, media, agent session history, and unpublished worktrees require separate recovery where needed. A reset removes any of those that exist only on that Mac. Managed configuration alone does not restore device approvals, the login Keychain, or OAuth sessions.

System LaunchDaemon definitions are encrypted separately and are outside chezmoi's home-directory apply. On a rebuild, decrypt and review each required plist in a private temporary directory, lint it, then install it explicitly:

```sh
private_stage="$(mktemp -d "${TMPDIR:-/tmp}/mini-1-plists.XXXXXX")"
dotfiles_source="$(chezmoi source-path)"
name=com.stout.tdarr-node.plist
chezmoi decrypt --output "$private_stage/$name" \
  "$dotfiles_source/.chezmoitemplates/mini-1-system/encrypted_$name.age" &&
  plutil -lint "$private_stage/$name" &&
  sudo install -o root -g wheel -m 0644 "$private_stage/$name" "/Library/LaunchDaemons/$name"
```

The second definition in that directory is the existing NFS mount job. Install a system job only when you intend to enable that service. Review required binaries and paths before loading any restored launch job, then remove the temporary files.

Bootstrap wires Betterleaks into the source checkout. When the configured repository-checks hooks directory is absent, bootstrap also enables Betterleaks for personal checkouts under `~/projects/src/github.com/TheOutdoorProgrammer/`. Run `bash ~/.bootstrap/personal-git-hooks.sh` after installing repository-checks to refresh the personal setting.

The private configuration preserves the MCP manifest and Claude Code's active user registrations in `~/.claude.json`. Bootstrap registers missing defaults from `~/.claude/mcp-servers.example.json`, whose credentials use environment references or provider sign-in. Claude's setup command takes server configuration as an argument.

## ReviewHatch on macOS

The Brewfile installs ReviewHatch from the Nerds Who Fish tap. Chezmoi tracks the shared review policy, Codex hooks, and user LaunchAgent. ReviewHatch runs the configured linters for native Codex patches. Ollie Hooks still runs its other configured checks.

On first setup, run `~/bin/reviewhatch setup` to create the prompt files and local storage. Create `~/Library/Logs/ReviewHatch` before loading the user LaunchAgent in the logged-in account. Open <http://127.0.0.1:41871> on the agent host. For a remote host, use an SSH tunnel or the authenticated proxy described in [ReviewHatch remote access](https://github.com/NerdsWhoFish/ReviewHatch/blob/main/docs/remote-access.md).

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

Run the isolated migration checks with `bash ~/.bootstrap/test-go-module-cache.sh`.
They use a temporary `GOENV` and leave the host's Go configuration unchanged.

## Updating GPG Keys after expiration

See [updating_keys.md](keys/updating_keys.md) in the keys directory.

## Notes

If you have trouble with SSH/GPG, try the following:

- run `gpgfix` this will run a command that will force your yubikey to, basically, restart
- run `gpg --card-status` not sure why but this fixes problems sometimes
