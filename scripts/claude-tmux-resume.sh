#!/usr/bin/env bash
# Run by tmux-resurrect in a restored pane that had Claude Code running: resume the session
# that pane had, from the folder it ran in, with the flags it was started with.
# claude-tmux-save-map.sh (a resurrect post-save hook) records pane -> session in $map.
set -u

map="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect/claude-sessions"
pane=$(tmux display -p -t "${TMUX_PANE:-}" '#S:#I.#P' 2>/dev/null)
line=$(awk -F'\t' -v p="$pane" '$1 == p { print; exit }' "$map" 2>/dev/null)

if [ -z "$line" ]; then
    echo "claude-tmux-resume: no saved Claude session for pane $pane; starting a new one" >&2
    exec claude
fi

id=$(cut -f2 <<<"$line")
flags=$(cut -f3 <<<"$line")

# Run from the folder Claude was running in when the save was taken.
cwd=$(cut -f4 <<<"$line")
[ -d "${cwd:-}" ] && cd "$cwd"

# shellcheck disable=SC2086  # flags are simple space-separated words saved by claude-tmux-save-map.sh
exec claude --resume "$id" $flags
