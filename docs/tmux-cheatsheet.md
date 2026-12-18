# Tmux Cheat Sheet

The prefix is **C-Space**. "prefix + x" means: press C-Space, let go, then press x. Keys marked *no prefix* work directly. To send a real C-Space to a program, press C-Space twice.

## Basics

| Keys | Action |
| --- | --- |
| prefix + r | Reload \~/.tmux.conf |
| prefix + d | Detach (session keeps running) |
| `tmux a` | Re-attach from the shell |
| prefix + s | List sessions |
| prefix + $ | Rename session |
| prefix + : | Command prompt |
| prefix + ? | List all key bindings |
| prefix + C-l | Clear the screen (C-l alone moves panes) |

## Sessions

`tmuxdaily` starts or attaches to a session with two windows, **shell** and **code**, each split top / bottom. Inside tmux it switches to the session instead.

| Command | Session |
| --- | --- |
| `tmuxdaily` | "Work" in \~/Projects |
| `tmuxdaily homelab` | "homelab" in \~/Projects/homelab |
| `tmuxdaily .` | Named after the current folder |
| `tmuxdaily ~/some/dir` | Named after that folder |
| prefix + O | Session picker (sessionx) |

## Panes

New panes open in the current folder.

| Keys | Action |
| --- | --- |
| prefix + v | Split side by side |
| prefix + h | Split top / bottom |
| C-h / C-j / C-k / C-l (*no prefix*) | Move left / down / up / right, also across Neovim splits |
| C-\\ (*no prefix*) | Jump to the previous pane |
| Alt + arrows (*no prefix*) | Move between panes |
| prefix + z | Zoom pane in / out |
| prefix + x | Close pane |
| prefix + q | Show pane numbers |
| prefix + { / } | Swap pane with previous / next |
| prefix + Space | Cycle through layouts |
| prefix + Alt + arrows | Resize pane (5 cells; prefix + Ctrl + arrows for 1) |
| prefix + o | Toggle typing into all panes at once (sync) |

## Windows

| Keys | Action |
| --- | --- |
| prefix + c | New window (current folder) |
| Shift + ← / → (*no prefix*) | Previous / next window |
| Ctrl + Shift + ← / → (*no prefix*) | Move window left / right |
| prefix + 1…9 | Go to window by number (starts at 1) |
| prefix + n / C-p | Next / previous window |
| prefix + w | Tree of all sessions and windows |
| prefix + , | Rename window |
| prefix + & | Close window |

In this config prefix + p is paste, not "previous window"; use prefix + C-p or Shift + ← instead.

## Copy & paste

Copying goes to the KDE clipboard (wl-copy, via tmux-yank).

| Keys | Action |
| --- | --- |
| prefix + \[ | Enter copy mode (scroll with vi keys or the mouse) |
| v | Start selection |
| C-v | Toggle block (rectangle) selection |
| y | Copy selection (you stay in copy mode) |
| / or ? | Search down / up |
| q | Leave copy mode |
| prefix + p | Paste tmux buffer |
| Mouse drag | Select and copy |
| prefix + y | Copy the shell command line to the clipboard |
| prefix + Y | Copy the pane's current folder path |

## Popups & notes

Notes live in \~/Projects/Notes.

| Keys | Action |
| --- | --- |
| prefix + e | Edit \~/.tmux.conf in Neovim |
| prefix + N | New note: type a name, or Enter for a timestamped one |
| prefix + M | Quick scratch note |
| prefix + F | Browse the notes folder |
| prefix + S | Yazi browser, Esc closes |

In Neovim, `:saveas ~/Projects/Notes/name.md` keeps a scratch note under a new name.


## Plugins

| Keys | Action |
| --- | --- |
| prefix + I | Install plugins (TPM) |
| prefix + U | Update plugins |
| prefix + Alt + u | Remove unused plugins |
| prefix + O | "(capital O)" Session picker (sessionx) |
| `tmuxifier new-session name` | Create a session layout (from the shell) |
| `tmuxifier load-session name` | Load that layout |
