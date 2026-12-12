#!/usr/bin/env bash
set -eu

source_dir=$(cd -- "$(dirname -- "$0")/moonlight" && pwd -P)
unit_dir=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user
unit=moonlight-unlock.service

install -Dm700 -- "$source_dir/moonlight-unlock" "$HOME/.local/libexec/moonlight-unlock"
install -Dm644 -- "$source_dir/$unit" "$unit_dir/$unit"
systemctl --user daemon-reload
systemctl --user enable "$unit"
systemctl --user restart "$unit"
