require "socket"

# mini-1 hosts remote agent sessions and uses a remote BuildKit builder.
agent_host = Socket.gethostname.split(".", 2).first == "mini-1"

tap "alexnabokikh/tfsort"
tap "cesarferreira/tap"
tap "ekristen/tap"
tap "fluxcd/tap"
tap "hudochenkov/sshpass"
tap "jwbargsten/misc"
tap "norwoodj/tap"
tap "plannotator/tap"
tap "romkatv/powerlevel10k"
tap "spacelift-io/spacelift"
tap "nerdswhofish/tap"

brew "age"
brew "agent-browser"
brew "ansible"
brew "aubio"       # beat detection for song-of-the-week hook snapping
brew "bat"
brew "betterleaks"
brew "buf"
brew "chezmoi"
brew "buildpacks/tap/pack"
brew "cmake"
brew "cloudflared" unless agent_host
brew "crane"       # pushes OCI image tarballs to a registry without a Docker engine
if agent_host
  brew "docker"
  brew "docker-credential-helper" # Provides docker-credential-osxkeychain.
end
brew "docker-buildx" # `docker build` needs it for $BUILDPLATFORM; wire it in via cliPluginsExtraDirs
brew "duti"
brew "ekristen/tap/aws-nuke"
brew "exiftool"
brew "fd"
brew "ffmpeg"      # cutting, levelling and crossfading audio
brew "fswatch"
brew "fzf"
brew "gawk"
brew "gh"
brew "ghq"        # joey's `git` wrapper depends on it (clone→ghq)
brew "git-lfs"
brew "git-town"   # joey's `git` wrapper depends on it (hack/sync/propose)
brew "glances"    # Serves host metrics for the Glance dashboard.
brew "go"
brew "golangci-lint"
brew "goreleaser"
brew "gopls"
brew "gnupg"
brew "hadolint"
brew "handbrake"  # Provides the HandBrakeCLI executable used by Tdarr.
brew "helm"
brew "hopenpgp-tools"
brew "hub"
brew "imagemagick" # composites the song-of-the-week credits tile
brew "jq"
brew "kind" unless agent_host
brew "kubectx"
brew "kubecm"
brew "kustomize"
brew "lazygit"
brew "lua-language-server"
brew "markdownlint-cli2"
brew "marksman"
brew "mas"
# mermaid-ascii has no formula in core and upstream publishes no tap, so it is
# NOT here — scripts/boot-update.sh `go install`s it (home repo ADR 0001).
brew "mise"
brew "neovim"
brew "node"
brew "languagetool"
brew "opa"
brew "opentofu"
brew "pinentry-mac"
brew "theoutdoorprogrammer/local/platypus" unless agent_host
brew "plannotator/tap/plannotator-tui"
brew "podman" unless agent_host
brew "protobuf"
brew "pyright"
brew "cesarferreira/tap/rip"
brew "ripgrep"
brew "ruff"
brew "selene"
brew "shellcheck"
brew "sops"
brew "hudochenkov/sshpass/sshpass"
brew "swiftlint"
brew "talosctl"
brew "telnet"
brew "terraform-docs"
# Keep the clean release available without shadowing mini-1's development build.
brew_bin = File.join(ENV.fetch("HOMEBREW_PREFIX", "/opt/homebrew"), "bin")
if agent_host && File.executable?(File.expand_path("~/bin/tofu-ls")) &&
   !File.executable?(File.join(brew_bin, "tofu-ls"))
  brew "tofu-ls", link: false
else
  brew "tofu-ls"
end
brew "tfsort"
brew "tmux"
brew "tree"
brew "uv"          # runs the nano-banana-pro image script's inline deps
uv "serena-agent"
brew "typescript-language-server"
brew "wget"
brew "yamllint"
brew "yarn"
brew "ykman"
brew "yt-dlp"      # pulls source audio for the song-of-the-week megamix
brew "ytt"
brew "yubico-piv-tool"
brew "zig"
brew "zsh-syntax-highlighting"
brew "oh-my-posh"

brew "fluxcd/tap/flux"
brew "norwoodj/tap/helm-docs"

cask "claude-code@latest" # Claude Code CLI, `claude`
cask "codex" # The mini-1 remote agent uses Codex's separate standalone installer.
cask "cursor-cli" # Cursor's terminal agent, `cursor-agent`, shares the Cursor subscription
cask "nerdswhofish/tap/fledge"
cask "google-chrome"
cask "gcloud-cli"
cask "nerdswhofish/tap/ollie-hooks"
cask "paseo"
cask "nerdswhofish/tap/reviewhatch"
cask "nerdswhofish/tap/trailwire"
cask "spacelift-io/spacelift/spacectl" # a cask since 1.25, not a formula; there is no core spacectl
cask "1password-cli"

mas "Apple Remote Desktop", id: 409907375

unless agent_host
  cask "arc"
  cask "alfred"
  cask "bruno"
  cask "cloudflare-warp"
  cask "discord"
  cask "docker-desktop"
  cask "drawio"
  cask "elgato-camera-hub"
  cask "elgato-stream-deck"
  cask "elgato-wave-link"
  cask "firefox"
  cask "font-fira-mono-nerd-font"
  cask "ghostty"
  cask "intellij-idea"
  cask "iterm2"
  cask "keybase"
  cask "languagetool-desktop"
  cask "moom"
  cask "mutedeck"
  cask "obs"
  cask "obsidian"
  cask "session-manager-plugin"
  cask "sequel-ace"
  cask "sublime-text"
  cask "synology-drive"
  cask "chatgpt"
  cask "1password"
  cask "visual-studio-code"
  cask "vorssaint"
  cask "zoom"

  mas "Apple Configurator", id: 1037126344
  mas "Slack", id: 803453959
  mas "The Unarchiver", id: 425424353
  mas "In Your Face: Meeting Reminder", id: 1476964367
  mas "Next Meeting", id: 1017470484
  mas "WireGuard", id: 1451685025
end

# Provision Apple Configurator and its supervision identity at the mini-1 console.
# Install full Xcode from the App Store or Apple Developer downloads for iOS builds
# so the host can select a compatible version and complete first-launch setup.
