#!/usr/bin/env bash
# tmux-resurrect post-save hook: record which Claude Code session runs in which pane, so
# claude-tmux-resume can reopen the same session after a restore (resurrect itself only
# sees the command "claude").
# Claude keeps ~/.claude/sessions/<pid>.json with each running session's id; the pid's
# TMUX_PANE leads to the pane's session:window.pane, which is what resurrect restores.
set -u

map="${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect/claude-sessions"
mkdir -p "$(dirname "$map")"
tmp="$map.tmp.$$"
: >"$tmp"
for f in "$HOME"/.claude/sessions/*.json; do
    [ -e "$f" ] || continue
    pid=$(basename "$f" .json)
    [ -r "/proc/$pid/environ" ] || continue
    tmux_pane=$(tr '\0' '\n' <"/proc/$pid/environ" | sed -n 's/^TMUX_PANE=//p')
    [ -n "$tmux_pane" ] || continue
    pane=$(tmux display -p -t "$tmux_pane" '#S:#I.#P' 2>/dev/null) || continue
    id=$(grep -o '"sessionId":"[^"]*"' "$f" | cut -d'"' -f4)
    [ -n "$id" ] || continue
    # Keep the flags that shape how the session runs; drop resume/continue/prompt arguments.
    flags=$(tr '\0' '\n' <"/proc/$pid/cmdline" | awk '
        /^--(permission-mode|model)$/ { want = $0; next }
        want != "" { printf "%s %s ", want, $0; want = ""; next }
        /^--dangerously-skip-permissions$/ { printf "%s ", $0 }')
    cwd=$(readlink "/proc/$pid/cwd")
    printf '%s\t%s\t%s\t%s\n' "$pane" "$id" "${flags% }" "$cwd" >>"$tmp"
done
mv "$tmp" "$map"
