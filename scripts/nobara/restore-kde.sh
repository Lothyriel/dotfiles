#!/usr/bin/env bash
set -eu

repo=$(cd -- "$(dirname -- "$0")/../.." && pwd -P)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
layout=plasma-org.kde.plasma.desktop-appletsrc
unit=plasma-plasmashell.service
systemctl --user is-active --quiet "$unit" || {
    echo "Run this from a terminal in your Plasma session." >&2
    exit 1
}
activity=$(qdbus-qt6 org.kde.ActivityManager /ActivityManager/Activities org.kde.ActivityManager.Activities.CurrentActivity)
if [[ ! $activity =~ ^[[:xdigit:]]{8}(-[[:xdigit:]]{4}){3}-[[:xdigit:]]{12}$ || $activity == 00000000-0000-0000-0000-000000000000 ]]; then
    echo "Plasma did not report a current activity." >&2
    exit 1
fi

backup=$(mktemp -d "$config_dir/plasma-layout-backup.XXXXXXXX")
echo "Previous KDE configuration will be saved in $backup"
next_layout="$backup/new-layout"
cp -- "$repo/kde.plasma.desktop" "$next_layout"
for desktop in 1 42; do
    kwriteconfig6 --file "$next_layout" --group Containments --group "$desktop" --key activityId "$activity"
done
set_wallpaper() {
    kwriteconfig6 --file "$next_layout" --group Containments --group "$1" \
        --group Wallpaper --group org.kde.image --group General --key Image "$repo/wallpapers/$2"
}
set_wallpaper 1 wallhaven-1qp2mw.jpg
set_wallpaper 42 nobara-winds1.webp
kwriteconfig6 --file "$next_layout" --group Containments --group 2 --group Applets --group 3 \
    --group Configuration --group General --key icon "$repo/icons/kickoff.svg"

systemctl --user stop "$unit"
replaced=()
recover() {
    for file in "${replaced[@]}"; do
        if [[ -L $backup/$file.link ]]; then
            mv -T -- "$backup/$file.link" "$config_dir/$file"
        elif [[ -f $backup/$file ]]; then
            mv -T -- "$backup/$file" "$config_dir/$file"
        else
            rm -f -- "$config_dir/$file"
        fi
    done
    systemctl --user start "$unit"
}
trap recover EXIT

# Read the final panel settings after Plasma has flushed its configuration.
next_shell="$backup/new-plasmashellrc"
if [[ -f $config_dir/plasmashellrc ]]; then
    cp -pL -- "$config_dir/plasmashellrc" "$next_shell"
fi
kwriteconfig6 --file "$next_shell" --group PlasmaViews --group 'Panel 2' --key floating 1
kwriteconfig6 --file "$next_shell" --group PlasmaViews --group 'Panel 2' --group Defaults --key thickness 46

next_input="$backup/new-kcminputrc"
if [[ -f $config_dir/kcminputrc ]]; then
    cp -pL -- "$config_dir/kcminputrc" "$next_input"
fi
set_flat_mouse_profile() {
    kwriteconfig6 --file "$next_input" --group Libinput --group "$1" --group "$2" \
        --group "$3" --key PointerAccelerationProfile 1
}
set_flat_mouse_profile 14139 4297 'Compx NK mouse NANO dongle'
set_flat_mouse_profile 4617 3 'libvirtualhid Mouse'

replace_config() {
    local file=$1
    if [[ -L $config_dir/$file ]]; then
        cp -Pp -- "$config_dir/$file" "$backup/$file.link"
    fi
    if [[ -f $config_dir/$file ]]; then
        cp -pL -- "$config_dir/$file" "$backup/$file"
    fi
    mv -T -- "$2" "$config_dir/$file"
    replaced+=("$file")
}
replace_config "$layout" "$next_layout"
replace_config plasmashellrc "$next_shell"
replace_config kcminputrc "$next_input"
systemctl --user start "$unit"
trap - EXIT
