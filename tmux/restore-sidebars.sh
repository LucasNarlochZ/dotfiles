#!/usr/bin/env bash

source "$HOME/.tmux/plugins/tmux-resurrect/scripts/helpers.sh"

snapshot="$(last_resurrect_file)"
sidebar_bin="$(tmux show-option -gqv @agent_sidebar_bin)"

[[ -f "$snapshot" && -x "$sidebar_bin" ]] || exit 0

printf -v sidebar_command '%q' "$sidebar_bin"

while IFS= read -r pane; do
    current_command="$(tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index} #{pane_current_command}' |
        awk -v pane="$pane" '$1 == pane { print $2 }')"

    case "$current_command" in
        zsh|bash|sh|fish)
            tmux set-option -p -t "=$pane" @pane_role sidebar
            tmux send-keys -t "=$pane" -l "$sidebar_command"
            tmux send-keys -t "=$pane" Enter
            ;;
    esac
done < <(awk -F '\t' '$1 == "pane" && $10 == "tmux-agent-sidebar" { print $2 ":" $3 "." $6 }' "$snapshot")
