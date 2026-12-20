#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "$0")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
interface=${1:-eno1}
sunshine_unit=app-dev.lizardbyte.app.Sunshine.service
desktop_entry=dev.lizardbyte.app.Sunshine.desktop
sunshine_conf="$config_dir/sunshine/sunshine.conf"

if [[ $EUID == 0 ]]; then
    echo "Run this as your desktop user from a KDE session." >&2
    exit 1
fi
systemctl --user is-active --quiet graphical-session.target
test -f "/usr/share/applications/$desktop_entry"
test -f /usr/share/wayland-sessions/plasma.desktop
if [[ $(nmcli -g GENERAL.TYPE device show "$interface") != ethernet ]]; then
    echo "Pass the name of a connected Ethernet interface as the first argument." >&2
    exit 1
fi
profile=$(nmcli -g GENERAL.CON-UUID device show "$interface")
nmcli connection modify uuid "$profile" 802-3-ethernet.wake-on-lan magic
nmcli device reapply "$interface"

# Update the two video settings in the existing Sunshine configuration.
mkdir -p -- "$(dirname -- "$sunshine_conf")"
touch -- "$sunshine_conf"
video_changed=false
set_video_option() {
    local key=$1 value=$2
    local pattern="^[[:blank:]]*$key[[:blank:]]*="
    if grep -qE "$pattern" "$sunshine_conf"; then
        if [[ $(grep -E "$pattern" "$sunshine_conf") == "$key = $value" ]]; then
            return
        fi
        sed --follow-symlinks -i -E "s/${pattern}.*/$key = $value/" "$sunshine_conf"
    else
        printf '\n%s = %s\n' "$key" "$value" >> "$sunshine_conf"
    fi
    video_changed=true
}
set_video_option capture kwin
set_video_option encoder vaapi

"$script_dir/install-moonlight-unlock.sh"
if ! cmp -s -- "/usr/share/applications/$desktop_entry" "$config_dir/autostart/$desktop_entry"; then
    install -Dm644 -- "/usr/share/applications/$desktop_entry" "$config_dir/autostart/$desktop_entry"
fi
if [[ $video_changed == true ]]; then
    systemctl --user restart "$sunshine_unit"
else
    systemctl --user start "$sunshine_unit"
fi

kwriteconfig6 --file kscreenlockerrc --group Daemon --key LockOnStart --type bool true
kreadconfig6 --file kscreenlockerrc --group Daemon --key LockOnStart --type bool

login_config=(--file /etc/plasmalogin.conf --group Autologin)
sudo kwriteconfig6 "${login_config[@]}" --key Session plasma
sudo kwriteconfig6 "${login_config[@]}" --key Relogin --type bool false
sudo kwriteconfig6 "${login_config[@]}" --key User "$(id -un)"
