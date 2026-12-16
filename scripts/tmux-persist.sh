#!/usr/bin/env bash
# Link the tmux and Alacritty configs, install the tmux plugins, and start
# the tmux server at login so the last saved sessions come back after a reboot.
set -euo pipefail

dotfiles="$(cd -- "$(dirname -- "$0")/.." && pwd)"

ln -sf "$dotfiles/tmux.conf" ~/.tmux.conf
mkdir -p ~/.config/alacritty
ln -sf "$dotfiles/alacritty.toml" ~/.config/alacritty/alacritty.toml

if [ ! -d ~/.tmux/plugins/tpm ]; then
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi
~/.tmux/plugins/tpm/bin/install_plugins

mkdir -p ~/.config/systemd/user
# Copy, not link: systemd cannot enable a unit linked from outside its search path
cp "$dotfiles/systemd/tmux.service" ~/.config/systemd/user/tmux.service
systemctl --user daemon-reload
systemctl --user enable tmux.service
if ! tmux has-session 2>/dev/null; then
    systemctl --user start tmux.service
fi
