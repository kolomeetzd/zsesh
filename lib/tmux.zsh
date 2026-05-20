#!/usr/bin/env zsh

# file: lib/tmux.zsh - Tmux session management functions for `zsesh`.

# tmux_is_running - Returns `true` if tmux is running or current shell is inside tmux.
tmux_is_running() {
    tmux_running=$(pgrep tmux)
    [[ -n $TMUX || -n $tmux_running ]]
}

# tmux_has_session - Checks if tmux session with given name that exists.
tmux_has_session() {
    tmux has-session -t "$1" 2>/dev/null
}

# tmux_new_session - Creates new detached tmux session (if it doesn't exist)
# with specified name and working directory.
tmux_new_session() {
    local name="$1" dir="$2"

    if ! tmux_is_running || ! tmux_has_session "$name"; then
        tmux new-session -ds "$name" -c "$dir"
    fi
}

# tmux_list_sessions - Lists active tmux sessions and excludes current one.
tmux_list_sessions() {
    if [[ -n "${TMUX}" ]]; then
        local current=$(tmux display-message -p '#S')
        tmux list-sessions -F "[TMUX] #{session_name}" 2>/dev/null | grep -vFx "[TMUX] $current"
    else
        tmux list-sessions -F "[TMUX] #{session_name}" 2>/dev/null
    fi
}

# tmux_switch_to - Switches or attaches to specified tmux session.
tmux_switch_to() {
    local name="$1"

    if [[ -n $TMUX ]]; then
        tmux switch-client -t "$name"
    else
        tmux attach-session -t "$name"
    fi
}
