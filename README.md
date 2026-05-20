# zsesh

`zsesh` - Zsh script that manages Tmux sessions.

Searches predefined directories with `fd`, lists active tmux sessions, lets you pick with `fzf` and instantly creates or attaches to the corresponding `tmux` session.

## Features

- Combines tmux sessions + project folders in one fuzzy list.
- Supports `:depth` suffix per path (only in `$ZSESH_PATHS` and `$ZSESH_PATHS_EXTRA`).
- Respects `$XDG_CONFIG_HOME/fd/ignore` and ignores `.git` directories.
- Zero-config default paths.

## Installation

1. Copy [`zsesh`](./zsesh) script to `$HOME/.local/bin/` (make sure `$HOME/.local/bin/` is in your `$PATH`).
2. Copy [`lib`](./lib) directory with helper functions to `$XDG_DATA_HOME/zsesh/` (full path: `~/.local/share/zsesh/lib/*.zsh`).

## Configuration

1. Copy [`zseshrc.example`](./zseshrc.example) to `$XDG_CONFIG_HOME/zsesh/zseshrc`.
2. Set default paths and depth via `$ZSESH_PATHS`, `$ZSESH_PATHS_EXTRA`, and `$ZSESH_MAXDEPTH`.

## Project structure

```text
zsesh
├── zsesh              # Main script
├── lib/
│   ├── health.zsh     # Dependency checks
│   ├── tmux.zsh       # Tmux helpers
│   └── paths.zsh      # Path parsing helpers
└── zseshrc.example    # Example config
```

## How to use it

Run `zsesh` -> fuzzy select -> tmux session ready.

```sh
# Interactive mode
zsesh

# Direct jump
zsesh ~/projects/myapp
zsesh myapp
```

### Zsh

```
# file: $ZDOTDIR/.zshrc

bindkey -s "^[f" "$HOME/.local/bin/zsesh^M"
bindkey -s "^[v" "$HOME/.local/bin/zsesh $XDG_CONFIG_HOME/tmux^M"
```

### Tmux

```
# file: $XDG_CONFIG_HOME/tmux/tmux.conf

bind-key -r f run-shell "tmux neww $HOME/.local/bin/zsesh"
bind-key -r T run-shell "$HOME/.local/bin/zsesh $XDG_CONFIG_HOME/tmux"
```

## Inspiration

Original idea from ThePrimeagen's workflow showcase videos:
- [Developer Productivity by ThePrimeagen | Preview](https://youtu.be/qd3mfYS_Xow?t=440).
- [My Developer Workflow - How I use i3, tmux, and vim](https://youtu.be/bdumjiHabhQ).
- [I made the greatest tool ever! | tmux & cht.sh & fzf](https://youtu.be/hJzqEAf2U4I).

Current script is my attempt to implement the same concept using native Zsh features.
Bonus: deeper dive into zsh-scripting, also `tmux`, `fzf`, and `fd` usage.
