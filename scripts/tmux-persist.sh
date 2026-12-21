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

install -Dm755 "$dotfiles/scripts/tmux-save.sh" ~/.local/libexec/tmux-save
install -Dm755 "$dotfiles/scripts/claude-tmux-save-map.sh" ~/.local/libexec/claude-tmux-save-map
install -Dm755 "$dotfiles/scripts/claude-tmux-resume.sh" ~/.local/bin/claude-tmux-resume
install -Dm755 "$dotfiles/scripts/claude-tmux-status.sh" ~/.local/libexec/claude-tmux-status

mkdir -p ~/.config/systemd/user
# Copy, not link: systemd cannot enable a unit linked from outside its search path
cp "$dotfiles"/systemd/tmux.service "$dotfiles"/systemd/tmux-save.{service,timer} ~/.config/systemd/user/
# The preset keeps the units enabled if something runs systemctl --user preset-all.
# systemd reads user presets only from system folders, so this one needs sudo.
sudo install -Dm644 "$dotfiles/systemd/50-tmux.preset" /etc/systemd/user-preset/50-tmux.preset
systemctl --user daemon-reload
systemctl --user enable tmux.service
systemctl --user enable --now tmux-save.timer
if ! tmux has-session 2>/dev/null; then
    systemctl --user start tmux.service
fi
