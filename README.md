# Restore the KDE desktop

Run these commands from a terminal in your new Nobara Plasma 6 session.

```sh
git clone https://github.com/Lothyriel/dotfiles.git
cd dotfiles
./scripts/nobara/restore-kde.sh
```

The script restores the desktop monitors, panel layout and size, pinned launchers, menu icon, and wallpapers for the current activity. It backs up the previous layout and panel settings in the directory it prints, then restarts the Plasma shell. Keep the checkout in place so KDE can load the icon and wallpapers.

The two pinned launchers use Alacritty and the Google Chrome Flatpak. Install those apps on the new system to use their pins.

The restore also saves a backup of `kcminputrc` and sets the flat acceleration profile for the Compx NK mouse receiver and the libvirtualhid virtual mouse. Log out and back in after restoring to use those settings. KDE stores acceleration per device, so a different mouse can have its own profile.

## Unlock KDE when Moonlight connects

The Nobara setup installs a user service alongside Sunshine. When a paired Moonlight client starts or resumes a stream, the service unlocks your active KDE session, including the physical monitor. After a reboot, sign in to KDE once.

If you already have the Sunshine RPM, run the installer from the checkout in your KDE session. You can run it again to update the service.

```sh
./scripts/nobara/install-moonlight-unlock.sh
```

To disable it, run `systemctl --user disable --now moonlight-unlock.service`.

## Keep tmux sessions across reboots

Alacritty opens straight into the tmux session `main`. tmux-resurrect and tmux-continuum save every session, window, pane and its contents. A systemd timer saves every 5 minutes, even with no terminal attached. A systemd user service starts the tmux server at login, which restores the last save, and saves once more at logout or shutdown.

```sh
sudo dnf install -y tmux alacritty
./scripts/tmux-persist.sh   # asks for sudo to install a systemd preset
```

Press `prefix + Ctrl-s` to save now and `prefix + Ctrl-r` to restore the last save. Saves are kept in `~/.local/share/tmux/resurrect`.

Panes running Claude Code reopen the same conversation. After every save, a resurrect hook records which session each pane runs (`~/.local/share/tmux/resurrect/claude-sessions`), and the restore runs `claude-tmux-resume`, which resumes that session from the folder it ran in, with its `--permission-mode`/`--model` flags. A pane with no recorded session starts a new one.
