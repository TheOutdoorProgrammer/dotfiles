require "socket"

# mini-1 uses a remote BuildKit builder with no local Docker engine.
mini_1 = Socket.gethostname.split(".", 2).first == "mini-1"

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
brew "buildpacks/tap/pack"
brew "cmake"
brew "cloudflared"
brew "crane"       # pushes OCI image tarballs to a registry without a Docker engine
if mini_1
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
brew "goreleaser"
brew "gnupg"
brew "hadolint"
brew "handbrake"  # Provides the HandBrakeCLI executable used by Tdarr.
brew "helm"
brew "hopenpgp-tools"
brew "hub"
brew "imagemagick" # composites the song-of-the-week credits tile
brew "jq"
brew "kind"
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
brew "languagetool"
brew "opa"
brew "pinentry-mac"
brew "plannotator/tap/plannotator-tui"
brew "podman"
brew "protobuf"
brew "pyright"
brew "cesarferreira/tap/rip"
brew "ripgrep"
brew "ruff"
brew "selene"
brew "shellcheck"
brew "sops"
brew "hudochenkov/sshpass/sshpass" # Used for the home NAS SSH access workflow.
brew "swiftlint"
brew "talosctl"
brew "telnet"
brew "terraform-docs"
brew "tofu-ls"     # OpenTofu language server shared by agents and editors
brew "tfsort"
brew "tmux"
brew "tree"
brew "uv"          # runs the nano-banana-pro image script's inline deps
brew "typescript-language-server"
brew "wget"
brew "yadm"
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

cask "arc"
cask "alfred"
cask "bruno"
cask "claude-code@latest" # Claude Code CLI, `claude`
cask "cloudflare-warp"
cask "codex"      # CLI package. The remote agent uses Codex's standalone installer.
cask "cursor-cli" # Cursor's terminal agent, `cursor-agent`, shares the Cursor subscription
cask "discord"
cask "docker-desktop" unless mini_1
cask "drawio"
cask "elgato-camera-hub"
cask "elgato-stream-deck"
cask "elgato-wave-link"
cask "firefox"
cask "nerdswhofish/tap/fledge"
cask "font-fira-mono-nerd-font"
cask "ghostty"
cask "google-chrome"
cask "gcloud-cli"
cask "intellij-idea"
cask "iterm2"
cask "keybase"
cask "languagetool-desktop"
cask "moom"
cask "mutedeck"
cask "obs"
cask "obsidian"
cask "nerdswhofish/tap/ollie-hooks"
cask "paseo"
cask "nerdswhofish/tap/trailwire"
cask "session-manager-plugin"
cask "sequel-ace"
cask "spacelift-io/spacelift/spacectl" # a cask since 1.25, not a formula; there is no core spacectl
cask "sublime-text"
cask "synology-drive"
cask "chatgpt"
cask "1password-cli"
cask "1password"
cask "vorssaint"
cask "zoom"

mas "Apple Configurator", id: 1037126344
mas "Slack", id: 803453959
mas "The Unarchiver", id: 425424353
mas "In Your Face: Meeting Reminder", id: 1476964367
mas "Next Meeting", id: 1017470484
mas "WireGuard", id: 1451685025

# Install full Xcode from the App Store or Apple Developer downloads for iOS builds
# so the host can select a compatible version and complete first-launch setup.
