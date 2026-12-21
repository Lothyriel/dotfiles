#!/usr/bin/env bash
# Install the build workstation setup for the current user: the rbuild build gate and its
# shared memory limit, the kache compiler cache (config, daemon, Cargo wiring) and the fish
# environment for Rust and mise. Safe to run again. A file it would replace is kept as
# <file>.bak-<timestamp>.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
stamp=$(date +%Y%m%d-%H%M%S)

backup() {
  if [[ -e $1 || -L $1 ]]; then
    mv "$1" "$1.bak-$stamp"
    echo "kept the previous $1 as $1.bak-$stamp"
  fi
}

# Symlink $1 (in this folder) to $2, unless it already points there.
link() {
  local src=$here/$1 dst=$2
  [[ $(readlink "$dst" 2>/dev/null) == "$src" ]] && return
  mkdir -p "$(dirname "$dst")"
  backup "$dst"
  ln -s "$src" "$dst"
  echo "linked $dst"
}

# Write $1 (in this folder) to $2 with __HOME__ replaced, unless the result is unchanged.
render() {
  local dst=$2 tmp
  tmp=$(mktemp)
  sed "s|__HOME__|$HOME|g" "$here/$1" > "$tmp"
  if cmp -s "$tmp" "$dst"; then rm "$tmp"; return; fi
  mkdir -p "$(dirname "$dst")"
  backup "$dst"
  mv "$tmp" "$dst"
  echo "wrote $dst"
}

link bin/rbuild "$HOME/.local/bin/rbuild"
link systemd/rbuild.slice "$HOME/.config/systemd/user/rbuild.slice"
link systemd/kache.service "$HOME/.config/systemd/user/kache.service"
link fish/workstation.fish "$HOME/.config/fish/conf.d/workstation.fish"
render kache/config.toml "$HOME/.config/kache/config.toml"
render cargo/config.toml "$HOME/.cargo/config.toml"

systemctl --user daemon-reload
if [[ -x $HOME/.local/share/mise/installs/github-kunobi-ninja-kache/latest/kache-engine ]]; then
  systemctl --user enable --now kache.service
else
  echo "kache is not installed yet: run 'mise use -g github:kunobi-ninja/kache', then this script again."
fi
