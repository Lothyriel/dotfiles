#!/usr/bin/env bash
# Install JetBrainsMono Nerd Font for the current user (Alacritty uses it; tmux and nvim icons need it).
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/JetBrainsMono.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
dest=~/.local/share/fonts/JetBrainsMonoNerdFont
mkdir -p "$dest"
tar -xJf "$tmp/JetBrainsMono.tar.xz" -C "$dest" --wildcards '*.ttf'
fc-cache -f "$dest"
