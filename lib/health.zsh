#!/usr/bin/env zsh

# file: lib/health.zsh - Dependency health check for `zsesh`.

# zsesh_check_deps - Checks wether all required dependencies are installed.
zsesh_check_deps() {
    local dependencies=(tmux fzf fd git)

    for dep in "${(@)dependencies}"; do
        if ! command -v "$dep" &>/dev/null; then
            print -u2 "deps_check: $dep is not installed"
            exit 1
        fi
    done
}
