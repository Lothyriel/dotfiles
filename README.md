# Restore the KDE desktop

For a full workstation restore, follow the [agent restore guide](AGENTS.md). It covers installation order, configuration backups, and verification for Nobara, WSL, and Windows.

Run these commands from a terminal in your new Nobara Plasma 6 session.

```sh
git clone https://github.com/Lothyriel/dotfiles.git
cd dotfiles
./scripts/nobara/restore-kde.sh
```

The script restores the desktop monitors, panel layout and size, pinned launchers, menu icon, and wallpapers for the current activity. It backs up the previous layout and panel settings in the directory it prints, then restarts the Plasma shell. Keep the checkout in place so KDE can load the icon and wallpapers.

The two pinned launchers use Alacritty and the Google Chrome Flatpak. Install those apps on the new system to use their pins.

The restore also saves a backup of `kcminputrc` and sets the flat acceleration profile for the Compx NK mouse receiver and the libvirtualhid virtual mouse. Log out and back in after restoring to use those settings. KDE stores acceleration per device, so a different mouse can have its own profile.

## Wake and connect with Moonlight

The Nobara setup configures this Radeon PC for unattended streaming. At boot, Plasma Login signs in your user and KDE starts locked. Sunshine starts in that session with KWin capture and VA-API hardware encoding. Starting or resuming a stream from a paired Moonlight client unlocks the same desktop you see on the physical monitor.

If the Sunshine RPM is already installed, restore the host from a terminal in your KDE Wayland session. Run as your normal user. The installer uses `sudo` for Plasma Login and enables magic-packet wake on the active Ethernet profile for `eno1`. Pass another interface name as the first argument if needed.

```sh
./scripts/nobara/install-moonlight-host.sh
```

On a fresh Sunshine installation, complete Moonlight pairing once. Automatic login takes effect at the next boot.

To restore the wake command on the LAN server, run the first command from this checkout. Run the second whenever you want to wake the PC.

```sh
ssh loty.click 'install -m 700 /dev/stdin ~/wake-pc' < scripts/nobara/moonlight/wake-pc
ssh loty.click ./wake-pc
```

The sender targets this PC’s Ethernet MAC `b4:2e:99:eb:d8:3f` on broadcast address `10.0.0.255`. Wake from suspend has been tested on this hardware. Wake from a full shutdown also depends on the firmware powering the Ethernet adapter.

For just the unlock service, run `./scripts/nobara/install-moonlight-unlock.sh`. To disable that service, run `systemctl --user disable --now moonlight-unlock.service`. To turn off boot autologin, run `sudo kwriteconfig6 --file /etc/plasmalogin.conf --group Autologin --key User --delete`.

## Keep tmux sessions across reboots

Alacritty opens straight into the tmux session `main`. tmux-resurrect and tmux-continuum save every session, window, pane and its contents. A systemd timer saves every 5 minutes, even with no terminal attached. A systemd user service starts the tmux server at login, which restores the last save, and saves once more at logout or shutdown.

```sh
sudo dnf install -y tmux alacritty
./scripts/tmux-persist.sh   # asks for sudo to install a systemd preset
```

Press `prefix + Ctrl-s` to save now and `prefix + Ctrl-r` to restore the last save. Saves are kept in `~/.local/share/tmux/resurrect`.

Panes running Claude Code reopen the same conversation. After every save, a resurrect hook records which session each pane runs (`~/.local/share/tmux/resurrect/claude-sessions`), and the restore runs `claude-tmux-resume`, which resumes that session from the folder it ran in, with its `--permission-mode`/`--model` flags. A pane with no recorded session starts a new one.

Each Claude Code window's label starts with a colored Nerd Font icon for its state: yellow hourglass working, orange hand waiting for you (permission prompt or question), purple cog turn over but background shells, subagents or monitors still running, green check ready, red cross the turn failed. `scripts/claude-tmux-status.sh` sets it from Claude Code hooks in `~/.claude/settings.json` (SessionStart, UserPromptSubmit, Pre/PostToolUse, PermissionRequest, Notification, Stop, Interrupt, StopFailure, SessionEnd), each running `~/.local/libexec/claude-tmux-status <working|waiting|stop|failed|clear>`.

## Fonts

`./scripts/install-fonts.sh` installs JetBrainsMono Nerd Font for the current user; Alacritty uses it, and the tmux and nvim icons need it.
