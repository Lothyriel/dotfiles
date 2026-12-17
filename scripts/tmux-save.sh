#!/usr/bin/env bash
# Save tmux sessions with tmux-resurrect, one save at a time.
# resurrect names each save after the current second. A second save in the
# same second would overwrite the first, find it unchanged, and delete it,
# leaving no save to restore. The lock and the pause keep saves apart.
set -eu

tmux has-session 2>/dev/null || exit 0

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/tmux-resurrect-save.lock"
flock 9
sleep 1
"$HOME/.tmux/plugins/tmux-resurrect/scripts/save.sh" quiet
