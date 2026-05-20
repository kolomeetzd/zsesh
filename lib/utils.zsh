#!/usr/bin/env zsh

# file: lib/utils.zsh
#
# Helper functions for zsesh: tmux management, path parsing, directory search.

### HEALTH CHECK ###

# Check whether all dependencies are installed.
zsesh_deps_check() {
    local dependencies=(tmux fzf fd git)

    for dep in "${(@)dependencies}"; do
        if ! command -v "$dep" &>/dev/null; then
            print -u2 "deps_check: $dep is not installed"
            exit 1
        fi
    done
}

### TMUX FUNCTIONS ###

# Check if tmux is running.
is_running() {
    tmux_running=$(pgrep tmux)
    [[ -n $TMUX || -n $tmux_running ]]
}

# Check if tmux already has selected session.
has_session() {
    tmux has-session -t "$1" 2>/dev/null
}

# Start new detached tmux session with specified session name and working directory.
new_session() {
    local name="$1" dir="$2"

    if ! is_running || ! has_session "$name"; then
        tmux new-session -ds "$name" -c "$dir"
    fi
}

# List active tmux sessions.
list_sessions() {
    if [[ -n "${TMUX}" ]]; then
        local current=$(tmux display-message -p '#S')
        tmux list-sessions -F "[TMUX] #{session_name}" 2>/dev/null | grep -vFx "[TMUX] $current"
    else
        tmux list-sessions -F "[TMUX] #{session_name}" 2>/dev/null
    fi
}

# Switch or attach to the selected session.
switch_to() {
    local name="$1"

    if [[ -n $TMUX ]]; then
        tmux switch-client -t "$name"
    else
        tmux attach-session -t "$name"
    fi
}

### PARSE PATHS ###

# Parses a path that may have an optional `:depth` suffix.
#
# Format: "path" or "path:depth".
# Example: "~/.config" or "~/projects:3".
#
# Returns values via the $reply array (standard Zsh convention):
#   reply[1]  -> path  (string)
#   reply[2]  -> depth (number or empty string if not specified)
#
# NOTE: Caller should assign the result immediately to local variables:
#       parse_path "$some_path"
#       local entry_path=${reply[1]} max_depth=${reply[2]}
#
zsesh_parse_path() {
    [[ -z "$1" ]] && { print -u2 "parse_path: missing argument"; return 1; }

    local entry="$1"
    local -r pattern='^([^:]+):([0-9]+)$'

    if [[ $entry =~ $pattern ]]; then
        reply=("${match[1]}" "${match[2]}")
    else
        reply=("$entry" "")
    fi
}

# Search directories inside given path with specified depth.
zsesh_fd_dirs() {
    for entry in "${(@)ZSESH_PATHS}"; do
        zsesh_parse_path "$entry" || { print -u2 "fd_dirs: failed to parse path"; return 1; }

        local entry_path=${reply[1]}
        local max_depth=${reply[2]:-${ZSESH_MAXDEPTH:-1}}

        [[ -d "$entry_path" ]] || { print -u2 "fd_dirs: not a directory: $entry_path"; return 1; }

        # By default ignores directories inside `.git`.
        # To add other exclusions, configure `$XDG_CONFIG_HOME/fd/ignore`.
        fd --type directory \
            --min-depth 1 --max-depth "$max_depth" \
            --exclude '.git' \
            . "$entry_path"
    done
}

zsesh_prep_list() {
    local sessions_rcode=0 dirs_rcode=0

    list_sessions || sessions_rcode=1
    zsesh_fd_dirs || dirs_rcode=1

    if ((sessions_rcode && dirs_rcode)); then
        print -u2 "prep_list: unable to form a list of tmux active sessions and directories"
        exit 1
    fi
}
