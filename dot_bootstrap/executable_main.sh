#!/bin/bash
# macOS bootstrap, run once after the initial chezmoi apply.
# Run this script directly to finish any steps that need a console session.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
. "$HERE/lib.sh"
case "$(uname -m)" in
  arm64) brew_prefix=/opt/homebrew ;;
  *) brew_prefix=/usr/local ;;
esac
export PATH="$brew_prefix/bin:$brew_prefix/sbin:$HOME/bin:$HOME/.local/bin:$PATH"
HOME_REPO="$HOME/projects/src/github.com/TheOutdoorProgrammer/home"
cd "$HOME" || exit 1

step() { printf '\n== %s\n' "$*"; }

step "Homebrew, jq and the 1Password CLI (everything else waits for the git identity)"
command -v brew >/dev/null 2>&1 ||
  { installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" &&
    /bin/bash -c "$installer"; } || exit 1
command -v jq >/dev/null 2>&1 || brew install jq || exit 1
command -v op >/dev/null 2>&1 || brew install --cask 1password-cli || exit 1

step "Git secrets gates"
source_dir="${1:-$(chezmoi source-path)}" || exit 1
command git -C "$source_dir" config --local core.hooksPath "$HOME/.config/git/hooks" || exit 1
bash "$HERE/personal-git-hooks.sh" || exit 1

step "1Password service account"
load_vault_service_account || exit 1
echo "ok: ~/OP.sh present"

step "configure Git signing identity"
# Before the bundle: the tracked ssh config routes every git@github.com clone
# (taps included) through this identity.
ensure_agent_identity || exit 1

if [ "$(hostname -s)" != "mini-1" ]; then
  step "local Platypus formula"
  brew tap-new theoutdoorprogrammer/local >/dev/null 2>&1 ||
    brew --repo theoutdoorprogrammer/local >/dev/null || exit 1
  local_tap=$(brew --repo theoutdoorprogrammer/local) || exit 1
  mkdir -p "$local_tap/Formula" || exit 1
  cp "$HERE/formula/platypus.rb" "$local_tap/Formula/platypus.rb" || exit 1
  brew trust theoutdoorprogrammer/local/platypus || exit 1
fi

step "Homebrew bundle (~/Brewfile is the tool list for every host)"
# One untrusted tap, even one the Brewfile never names, makes `brew bundle`
# refuse the whole batch with reasonless "has failed!" lines; trust the
# Brewfile's taps (tap lines and owner/tap/name entries) and every local tap.
{
  sed -n 's/^[[:space:]]*tap "\([^"]*\)".*/\1/p' "$HOME/Brewfile"
  sed -En 's/^[[:space:]]*(brew|cask) "([^"/]*\/[^"/]*)\/[^"]*".*/\2/p' "$HOME/Brewfile"
  brew tap
} | sort -u | while read -r tap; do
  [ "$tap" = "theoutdoorprogrammer/local" ] && continue
  brew trust "$tap" >/dev/null 2>&1 || true
done
# The bundle's cask downloads once filled mini-1 to 97 percent and stopped the
# K3s VM; refuse to start it without headroom.
free_gb=$(df -g / | awk 'NR == 2 { print $4 }')
if brew bundle check --file="$HOME/Brewfile" --no-upgrade >/dev/null 2>&1; then
  echo "ok: Brewfile packages already installed"
elif [ "${free_gb:-0}" -lt 25 ]; then
  echo "only ${free_gb} GB free on /: skipping brew bundle until there is 25 GB (brew cleanup -s --prune=all, go clean -cache)"
else
  # Bundle selects the newest Homebrew Python, which Serena may not support yet.
  if command -v uv >/dev/null 2>&1 || brew install uv; then
    if ! uv tool list | grep '^serena-agent v' >/dev/null; then
      uv tool install --python 3.13 serena-agent || echo "could not install Serena with Python 3.13"
    fi
  fi
  brew bundle install --file="$HOME/Brewfile" --no-upgrade ||
    echo "some Brewfile entries did not install; casks with installers and Mac App Store apps need a console session, rerun \`brew bundle\` there"
  brew cleanup -s --prune=all >/dev/null 2>&1
fi

if [ "$(hostname -s)" != "mini-1" ]; then
  step "Viking Studio URL handler"
  bash "$HERE/viking-handler.sh" || exit 1
fi

step "GitHub CLI"
if gh auth status >/dev/null 2>&1; then
  echo "ok: gh already authenticated"
else
  vault_get "GitHub Personal Access Token" | gh auth login --with-token || exit 1
fi

step "oh-my-zsh and zsh-completions"
[ -d "$HOME/.oh-my-zsh" ] ||
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
ZC="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-completions"
[ -d "$ZC" ] || git clone -q ssh://git@github.com/zsh-users/zsh-completions.git "$ZC"

step "mise runtimes from ~/.tool-versions (Go stays a brew formula, see the home repo)"
mise settings set auto_install true &&
  mise install &&
  mise reshim || exit 1

step "npm globals"
mise exec -- npm install --global expo-cli commitizen cz-customizable >/dev/null || exit 1

step "default apps and macOS defaults"
for ext in md txt yaml yml sh js config json html css ts tsx jsx rb py go; do
  duti -s com.sublimetext.4 ".$ext" all 2>/dev/null
done
defaults -currentHost write com.apple.dock tilesize -float 36
defaults -currentHost write com.apple.dock show-recents -bool false
defaults -currentHost write com.apple.AppleMultitouchTrackpad TrackpadCornerSecondaryClick -int 2
defaults -currentHost write -g com.apple.swipescrolldirection -bool false
defaults -currentHost write -g com.apple.mouse.scaling -float "3.0"

step "gh copilot extension"
grep -q gh-copilot <<< "$(gh extension list 2>/dev/null)" || gh extension install github/gh-copilot

step "agent-slack"
command -v agent-slack >/dev/null 2>&1 ||
  curl -fsSL https://raw.githubusercontent.com/stablyai/agent-slack/main/install.sh | sh

step "home repo"
if [ -d "$HOME_REPO" ]; then
  git -C "$HOME_REPO" pull -q --ff-only || echo "home repo is not fast-forwardable here; boot-update reconciles it"
else
  ghq get TheOutdoorProgrammer/home || exit 1
fi
if ! home_repo_root="$(git -C "$HOME_REPO" rev-parse --show-toplevel)" ||
  ! [ "$home_repo_root" -ef "$HOME_REPO" ]; then
  echo "The home repository is missing or incomplete at $HOME_REPO" >&2
  exit 1
fi

step "repo Go CLIs (joey, hoot, boards, custom-ollie-rules)"
ensure_go_module_cache "$HOME/Library/Caches/go-mod.noindex" || exit 1
# Homebrew's go defaults GOTOOLCHAIN=local, so a go.work toolchain bump fails
# `go vet` from any non-login shell (this one, hooks, gopls). Persist auto.
go env -w GOTOOLCHAIN=auto || exit 1
export GOTOOLCHAIN=auto
cli_install_failed=0
for dir in "$HOME_REPO"/*/; do
  if [ -f "$dir/Makefile" ] && [ -f "$dir/go.mod" ]; then
    make -C "$dir" install || { echo "install failed for $dir" >&2; cli_install_failed=1; }
  fi
done
[ "$cli_install_failed" -eq 0 ] || exit 1

step "Claude Code MCP servers"
MCP_CONFIG="$HOME/.claude/mcp-servers.example.json"
# An unauthenticated `claude mcp …` blocks forever instead of failing, and
# sign-in is interactive, so a fresh Mac defers this until `claude` has run.
if [ ! -f "$HOME/.claude/.credentials.json" ]; then
  echo "skip: Claude Code is not signed in here; run \`claude\` at the console once, then rerun \`bash ~/.bootstrap/main.sh\` for the MCP servers"
elif [ -f "$MCP_CONFIG" ] && command -v claude >/dev/null 2>&1; then
  for server in $(jq -r 'keys[]' "$MCP_CONFIG"); do
    claude mcp get "$server" >/dev/null 2>&1 && continue
    config="$(jq -c --arg server "$server" --arg home "$HOME" '
      .[$server] | walk(
        if type == "string" and startswith("${HOME}/")
        then $home + ltrimstr("${HOME}")
        else .
        end
      )
    ' "$MCP_CONFIG")"
    claude mcp add-json "$server" "$config" -s user && echo "mcp: $server"
  done
fi

step "Claude skills"
link_claude_skills() {
  local src="$1" dir name target
  [ -d "$src" ] || return 0
  mkdir -p "$HOME/.claude/skills"
  for dir in "$src"/*/; do
    [ -d "$dir" ] || continue
    name=$(basename "$dir")
    target="$HOME/.claude/skills/$name"
    [ -e "$target" ] || [ -L "$target" ] || { ln -s "${dir%/}" "$target" && echo "skill: $name"; }
  done
}
link_claude_skills "$HOME/.agents/skills"
link_claude_skills "$HOME_REPO/skills"

step "agent integrations: Herdr, skills, Moshi"
if command -v herdr >/dev/null 2>&1; then
  for agent in claude codex cursor; do
    herdr integration install "$agent" >/dev/null 2>&1 && echo "herdr integration: $agent"
  done
fi
mise exec -- npx -y skills add herdrdev/herdr --skill herdr -g -y >/dev/null 2>&1 && echo "skill: herdr"
# Only hosts that opted into Moshi (have moshi-hook) get its skill and hooks.
# Always --skill: rjyo/moshi-skill also ships the author's Google Play skill.
if command -v moshi-hook >/dev/null 2>&1; then
  mise exec -- npx -y skills add rjyo/moshi-skill --skill moshi-best-practices -g -y >/dev/null 2>&1 && echo "skill: moshi-best-practices"
  for agent in claude codex cursor; do
    moshi-hook install --target "$agent" >/dev/null 2>&1 && echo "moshi-hook: $agent"
  done
fi

step "boot-update LaunchAgent"
PLIST="$HOME/Library/LaunchAgents/zone.stout.boot-update.plist"
domain="gui/$(id -u)"
mkdir -p "$(dirname "$PLIST")" "$HOME/Library/Logs" || exit 1
if [ ! -f "$PLIST" ]; then
  cp "$HOME_REPO/scripts/zone.stout.boot-update.plist" "$PLIST" || exit 1
fi
if ! launchctl print "$domain/zone.stout.boot-update" >/dev/null 2>&1; then
  if launchctl bootstrap "$domain" "$PLIST"; then
    echo "boot-update agent loaded"
  else
    echo "Could not load the boot-update agent. Rerun \`bash ~/.bootstrap/main.sh\` from a logged-in macOS session." >&2
    exit 1
  fi
fi

printf '\nbootstrap done\n'
