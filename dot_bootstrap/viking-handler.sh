#!/bin/bash
set -euo pipefail

here=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
app="$HOME/Applications/Viking Studio.app"
if [ -L "$app" ]; then
  echo "Refusing to replace a symlink at $app" >&2
  exit 1
fi
if [ -e "$app" ]; then
  identifier=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Contents/Info.plist") || exit 1
  if [ "$identifier" != "zone.stout.viking-studio" ]; then
    echo "Refusing to replace an unrelated application at $app" >&2
    exit 1
  fi
fi
mkdir -p "$HOME/Applications"
platypus_app="$(brew --prefix theoutdoorprogrammer/local/platypus)/Platypus.app"
if [ ! -e "$HOME/Applications/Platypus.app" ]; then
  ln -s "$platypus_app" "$HOME/Applications/Platypus.app"
fi
build_dir=$(mktemp -d "${TMPDIR:-/tmp}/viking-handler.XXXXXXXX")
trap 'rm -rf "$build_dir"' EXIT

platypus -a "Viking Studio" -o None -I zone.stout.viking-studio \
  -p /usr/bin/ruby -B -R -U viking "$here/viking-url.rb" "$build_dir/Viking Studio.app"
if [ -d "$app" ]; then
  rm -rf "$app"
fi
mv "$build_dir/Viking Studio.app" "$app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
duti -s zone.stout.viking-studio viking
