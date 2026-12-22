# Restoring these dotfiles

Start in the checkout and run `git status --short --branch`. Keep local edits, particularly the Plasma layout. Use the checkout at its final path because the configuration links, wallpapers, and menu icon refer back to it. Run Linux restore commands as the target user. Run the KDE steps inside that user's graphical session.

Choose the sections for the target machine. For the Nobara desktop, follow the package, user configuration, Plasma, and streaming sections in order. The WSL, Windows, Rider, DCS, and remote wake sender instructions apply to their respective installations.

## Nobara packages and shell

Use [the Nobara setup notes](scripts/nobara/setup.sh) as the package and settings inventory. Apply the relevant blocks individually. The file mixes Bash and Fish syntax, includes a literal `//` tmux keystroke reminder, and has an incomplete `dnf install npm -` command. Install `npm` normally and run Fisher and Agnoster commands in Fish.

- Restore the recorded Flatpaks and the two user Flatpak overrides. Preserve any existing custom `~/.XCompose` before fetching the version specified in the notes. Check `flatpak list --app`, `flatpak override --user --show`, and `flatpak override --user --show com.google.Chrome`. Chrome and Alacritty provide the saved KDE panel launchers.
- Install the listed terminal, development, and CLI packages before loading their configs. The notes include the LazyGit and Sunshine COPRs, Rust and Cargo tools, .NET 10, Git identity, GitHub CLI, and Fly CLI. Use the recorded Git identity when restoring the owner's account. Let the user complete interactive authentication if credentials are needed.
- Set the login shell to the installed Fish path with `chsh` as in the notes. Install Fisher and the Agnoster theme before linking the saved Fish config, so theme setup cannot edit the checkout through the link. The saved config uses `eza`, `zoxide`, and a PNPM path under `/home/jx`. Adapt that path locally for a different account.

## User configuration links

The mappings below match [the Fish link script](scripts/nobara/symlink_configs.sh). That script assumes `~/repos/dotfiles` and can nest a link inside an existing directory. Use this Bash block from the checkout to handle existing files, directories, and symlinks. Each replaced destination gets a sibling backup directory whose name is printed.

```bash
set -e
repo=$(git rev-parse --show-toplevel)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}

link_config() {
    local src=$1 dst=$2 backup
    [[ -e "$src" ]] || return 1
    if [[ -L "$dst" && "$src" -ef "$dst" ]]; then return 0; fi
    mkdir -p -- "$(dirname -- "$dst")"
    if [[ -e "$dst" || -L "$dst" ]]; then
        backup=$(mktemp -d -- "$dst.before-restore.XXXXXXXX")
        mv -T -- "$dst" "$backup/original"
        printf 'Previous %s saved in %s\n' "$dst" "$backup"
    fi
    ln -sT -- "$src" "$dst"
}

link_config "$repo/nvim" "$config_dir/nvim"
link_config "$repo/config.fish" "$config_dir/fish/config.fish"
link_config "$repo/alacritty.toml" "$config_dir/alacritty/alacritty.toml"
link_config "$repo/tmux.conf" "$HOME/.tmux.conf"
```

- **Neovim**. Link the entire `nvim/` directory to include LazyVim extras, Lua plugins, and the lockfile. Start Neovim to bootstrap lazy.nvim, run `:Lazy restore` to apply the pinned revisions, then check `:checkhealth` and `:Mason` for missing tools.
- **Fish and Alacritty**. Run `./scripts/install-fonts.sh` first: Alacritty, the tmux icons and Neovim use JetBrainsMono Nerd Font. Check `fish -n "$config_dir/fish/config.fish"`, launch an interactive Fish shell, and open Alacritty. The saved terminal config requests 200 columns, 45 lines, and 0.9 opacity.
- **tmux**. After linking the configs and installing Fish, tmux, and Alacritty, run `./scripts/tmux-persist.sh`. It installs TPM plugins, the save and Claude Code resume helpers, the user units, and the system preset. Verify `systemctl --user is-enabled tmux.service tmux-save.timer` and `systemctl --user is-active tmux-save.timer`. Open Alacritty and confirm it attaches to the `main` session. See the [README](README.md#keep-tmux-sessions-across-reboots) for the save and restore keys.
- **Rider**. When Rider is installed at `/opt/rider`, link `apps/rider.desktop` to `${XDG_DATA_HOME:-$HOME/.local/share}/applications/rider.desktop` using the same helper. Verify the launcher's `Exec` and `Icon` paths exist and the application opens from KDE.

## Build workstation

On a machine that runs parallel Rust builds, install kache with `mise use -g github:kunobi-ninja/kache`, then run `./workstation/install.sh`. It links the `rbuild` build gate, its shared memory limit (`rbuild.slice`), the kache daemon and the Fish environment, and writes the kache and Cargo configs with the user's home filled in. Files it replaces are kept as `<file>.bak-<timestamp>`. See [the workstation README](workstation/README.md).

Verify `systemctl --user is-active kache.service`, `systemctl --user show -p MemoryMax rbuild.slice` (18G), and that `rbuild bash -c 'cat /proc/self/cgroup'` runs inside `rbuild.slice`.

## Plasma desktop

Run `./scripts/nobara/restore-kde.sh` from the logged-in Plasma 6 session. It maps the saved layout to the current activity, resolves the bundled wallpapers and Kickoff icon, sets panel thickness and floating mode, and restores flat acceleration for the two saved mice. It restarts Plasma Shell and prints the backup directory. Keep that path for recovery.

Verify `systemctl --user is-active plasma-plasmashell.service`, the two desktop wallpapers on the configured screens, the pinned launchers, and the panel. Read the thickness with `kreadconfig6 --file plasmashellrc --group PlasmaViews --group 'Panel 2' --group Defaults --key thickness` (expected `46`). Mouse settings take effect at the next login.

## Sunshine, Moonlight, and Wake-on-LAN

On the Radeon streaming host, install the Sunshine RPM and identify the connected wired device with `nmcli device status`. Run `./scripts/nobara/install-moonlight-host.sh eno1`, substituting the active Ethernet interface if it differs. This is the installer referenced in the Nobara package notes. It includes the unlock service. For an unlock-only restore, use `./scripts/nobara/install-moonlight-unlock.sh`.

The full installer enables magic-packet wake, KWin capture, VA-API encoding, Sunshine autostart, Plasma automatic login, and KDE lock-on-start. A paired Moonlight client unlocks the physical desktop. Complete pairing once on a fresh host.

```bash
iface=eno1  # use the interface passed to the installer
profile=$(nmcli -g GENERAL.CON-UUID device show "$iface")
nmcli -g 802-3-ethernet.wake-on-lan connection show uuid "$profile"  # magic
kreadconfig6 --file /etc/plasmalogin.conf --group Autologin --key User  # desktop user
kreadconfig6 --file kscreenlockerrc --group Daemon --key LockOnStart  # true
systemctl --user is-enabled moonlight-unlock.service
systemctl --user is-active moonlight-unlock.service app-dev.lizardbyte.app.Sunshine.service
```

Restore the sender on `loty.click` using the SSH install command in the [README](README.md#wake-and-connect-with-moonlight). The stored MAC and broadcast address belong to this PC and LAN. Verify them before deploying the sender for another machine. For a live test, wake the sleeping host with `ssh loty.click ./wake-pc`, connect from a paired client, and confirm the desktop unlocks and shows a picture. After a stream starts, inspect the Sunshine user journal for KWin capture and the negotiated `*_vaapi` encoder. Record suspend wake and cold-boot login separately when testing.

## DCS controller profiles

For the DCS Wine installation, inspect [the DCS link script](games/dcs/link.sh) for the saved prefix. With the game closed, use the same Bash link helper to link `$repo/games/dcs` at the game's `Saved Games/DCS/InputUserProfiles` destination. The recorded full destination is `$HOME/Games/dcs-world/drive_c/users/steamuser/Saved Games/DCS/InputUserProfiles`. Locate the actual prefix first if the install moved. Verify that both `stick.diff.lua` and `throttle.diff.lua` are visible from the destination and available to load in DCS.

## Fedora Remix under WSL

Use [the Fedora Remix notes](scripts/wsl-fedoraremix.sh) for its packages, Git settings, Fish theme, Rust tools, .NET 9, and Fly/GitHub login. The tarball commands assume x86-64 and pin Neovim to 0.11.2. Check existing installations before replacing anything under `/opt` or `/usr/local`.

Reuse the user configuration mappings above for the tools installed in WSL. The historical Neovim clone line puts the entire repo at `~/.config/nvim`; the required entry point is `~/.config/nvim/init.lua` from the repo's **nvim subdirectory**. The WSL notes also append Fish aliases and paths. Compare them with the linked config first and put any WSL-specific additions in a local Fish `conf.d` file. Verify `nvim --version`, Fish startup, `dotnet --list-sdks`, and the tools installed from the WSL notes.

## Windows

Use [the Windows provisioning notes](scripts/windows.ps1) in an elevated PowerShell on the Windows target. They cover Chocolatey packages, Store and GPU driver tasks, Hyper-V, and Ubuntu 24.04 under WSL. Commented package commands are optional. The Fedora Remix instructions apply inside a Fedora distro. Verify installed packages with `choco list`, Hyper-V with `Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V`, and distributions with `wsl --list --verbose`. Coordinate a required Windows restart with the user.

`scripts/disable_defender.reg` is a separate machine-wide antivirus policy artifact. Leave it out of a general workstation restore.

Finish by reporting the settings applied, backup locations, verification results, and any pending pairing, sign-in, or reboot test. Check `git status --short` again to distinguish restore effects from changes present at the start.
