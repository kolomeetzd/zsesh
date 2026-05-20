#!/usr/bin/env zsh

# file: lib/utils.zsh - Path parsing and directory discovery for `zsesh`.

# zsesh_parse_path - Parses path that may include optional `:depth` suffix.
#
# Format: "path" or "path:depth".
# Example: "~/.config" or "~/projects:3".
#
# Sets `$reply` array (standard Zsh convention):
#   reply[1]  -> path
#   reply[2]  -> depth (empty if omitted)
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

# zsesh_fd_dirs - Search directories in all configured `$ZSESH_PATHS` using `fd`.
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

# zsesh_prep_list - Prepares combined list of tmux sessions and project directories.
zsesh_prep_list() {
    local sessions_rcode=0 dirs_rcode=0

    tmux_list_sessions || sessions_rcode=1
    zsesh_fd_dirs || dirs_rcode=1

    if ((sessions_rcode && dirs_rcode)); then
        print -u2 "prep_list: unable to form a list of tmux active sessions and directories"
        exit 1
    fi
}
