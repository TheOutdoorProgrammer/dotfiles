---
dusk: v1alpha1
namespace: stout
kind: repository
name: dotfiles
title: Dotfiles
attributes:
  manager: chezmoi
  visibility: public
---

Personal dotfiles are managed with [chezmoi](https://www.chezmoi.io/) from a conventional Git checkout.
Chezmoi applies that source state to the home directory and renders the machine-facts file from the live system.

The shell side is `.zshrc` plus `functions.sh`, which holds the small helper functions and the wrappers, including a `git()` function that shadows git with a personal wrapper CLI.
`Brewfile` and `.tool-versions` carry packages and runtime versions, `.config/` carries editor, terminal and prompt configuration, and `.claude/` and `.agents/` carry agent configuration and vendored agent skills.
`~/.bootstrap/main.sh` installs Homebrew dependencies, runtimes, and macOS defaults on a new machine.

## Gotchas

This is a public repository. Keep secrets in the vault or in chezmoi's age-encrypted source files.
The age identity stays in the CLI vault. `secrets.sh` fetches values from the vault at shell startup.

**`.claude/CLAUDE.md` is a symlink into a different repository.**
On a machine that has not cloned that one it dangles, and agent context comes up empty without saying why.

`dusk.md` and `README.md` describe the source repository and stay in the checkout.
