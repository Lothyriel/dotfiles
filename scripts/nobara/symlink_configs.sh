#!/usr/bin/env fish

set dotfiles $HOME/repos/dotfiles
ln -sf $dotfiles/nvim ~/.config/nvim
mkdir -p ~/.config/alacritty && ln -sf $dotfiles/alacritty.toml ~/.config/alacritty/alacritty.toml
ln -sf $dotfiles/config.fish ~/.config/fish/config.fish
ln -sf $dotfiles/tmux.conf ~/.tmux.conf
mkdir -p ~/.config/systemd/user ~/.local/libexec && install -m755 $dotfiles/scripts/tmux-save.sh ~/.local/libexec/tmux-save
cp $dotfiles/systemd/tmux.service $dotfiles/systemd/tmux-save.service $dotfiles/systemd/tmux-save.timer ~/.config/systemd/user/
sudo install -Dm644 $dotfiles/systemd/50-tmux.preset /etc/systemd/user-preset/50-tmux.preset
