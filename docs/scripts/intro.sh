#!/usr/bin/env bash
# Records docs/public/intro.mp4 from docs/scripts/intro.tape (needs vhs: brew install vhs).
# Runs nvim with a throwaway history holding only this repo's files, so the Recent files and
# Projects boxes show nothing private, and restores your saved theme and dashboard art afterwards.
set -euo pipefail
cd "$(dirname "$0")/../.."

data="$(nvim --headless --clean -c 'lua io.write(vim.fn.stdpath("data"))' -c 'qa!' 2>&1)"
tmp="$(mktemp -d)"
trap 'for f in last_theme dashboard_art; do if [ -e "$tmp/$f" ]; then cp "$tmp/$f" "$data/$f"; else rm -f "$data/$f"; fi; done; rm -rf "$tmp"' EXIT
for f in last_theme dashboard_art; do [ -e "$data/$f" ] && cp "$data/$f" "$tmp/$f"; done

echo catppuccin-macchiato >"$data/last_theme"
echo owl >"$data/dashboard_art"

export INTRO_SHADA="$tmp/intro.shada"
nvim --headless -i "$INTRO_SHADA" \
  -c 'e README.md' -c 'e docs/index.md' -c 'e init.lua' -c 'e lua/plugins/colorscheme.lua' \
  -c 'e lua/insomnia/theme.lua' -c 'e lua/plugins/dashboard.lua' -c 'qa!' >/dev/null 2>&1

mkdir -p docs/scripts/out
vhs docs/scripts/intro.tape

# Poster frame for the docs page, shown until the video starts
ffmpeg -loglevel error -y -i docs/scripts/out/welcome.png -q:v 4 docs/public/intro-poster.jpg
