#!/usr/bin/env bash
# Claude Code hook: show the session's state as a colored icon in front of its tmux window name.
#   hourglass (yellow) working      hand (orange) waiting for you
#   cog (purple) turn over, background work still running
#   check (green) ready             cross (red) the turn failed (API error)
# Icons are Nerd Font glyphs (JetBrainsMono Nerd Font). The icon lives in the window option
# @claude and its color in @claude_fg; tmux.conf puts both in the window label.
# Usage (from ~/.claude/settings.json hooks): claude-tmux-status working|waiting|stop|failed|clear
set -u

[ -n "${TMUX_PANE:-}" ] || exit 0

set_icon() {
    tmux set-option -w -q -t "$TMUX_PANE" @claude "$1" \; set-option -w -q -t "$TMUX_PANE" @claude_fg "$2" 2>/dev/null
}

case "${1:-}" in
working) set_icon $'\xef\x89\x92' '#E5C07B' ;;
waiting) set_icon $'\xef\x89\x96' '#FF9E3B' ;;
failed) set_icon $'\xef\x81\x97' '#E06C75' ;;
clear) tmux set-option -w -q -u -t "$TMUX_PANE" @claude \; set-option -w -q -u -t "$TMUX_PANE" @claude_fg 2>/dev/null ;;
stop)
    # Stop input lists the session's background tasks (shells, subagents, monitors, workflows).
    # Keep the last Stop input (per pane) for debugging the icon.
    input=$(cat)
    printf '%s\n' "$input" >"${XDG_RUNTIME_DIR:-/tmp}/claude-tmux-status-${TMUX_PANE#%}.json" 2>/dev/null
    running=$(printf '%s' "$input" | jq -r '[.background_tasks // [] | .[]
        | select((.status // "running") | test("^(running|pending|in_progress)$"))] | length' 2>/dev/null)
    if [ "${running:-0}" -gt 0 ]; then set_icon $'\xef\x80\x93' '#C678DD'; else set_icon $'\xef\x81\x98' '#98C379'; fi
    ;;
esac
exit 0
