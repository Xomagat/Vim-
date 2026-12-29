# Vim- — Documentation (EN)

> This is a joke project. The docs are real, the seriousness is not.

Vim- is a tiny terminal text editor written in FAB# with a small native C++ layer. It can open a file, edit text in three modes, save changes, and quit. A lot is missing for now — but for a joke project, that's enough.

Russian version: [DOC-RU.md](DOC-RU.md)

## Contents

- [Overview](#overview)
- [How to run](#how-to-run)
- [Modes](#modes)
- [Controls](#controls)
- [Commands](#commands)
- [Syntax highlighting](#syntax-highlighting)
- [Install scripts](#install-scripts)
- [Limitations and notes](#limitations-and-notes)

## Overview

Vim- is a minimalist Vim-flavored toy editor:
- it has **NORMAL / INSERT / COMMAND** modes;
- text is stored as a list of strings (`list<string>`);
- the screen is rendered manually using ANSI escape sequences;
- the terminal is switched to raw mode through native C++ functions;
- input is read key by key;
- it has simple JSON-based syntax highlighting.

The project is intentionally small. It's not an "editor framework", just a fun little hack.

## How to run

When you run `vimm.exe` (or a build you made), you can pass a file path:

```bash
vimm path\to\file.txt
```

If no argument is passed, Vim- opens an empty buffer named `[No Name]`.

## Modes

- `Normal` — navigation and single-key commands (plus a couple of multi-key commands).
- `Insert` — text input.
- `Command` — command-line input after `:`.

## Controls

### Normal mode

- `i` — enter Insert mode.
- `a` — enter Insert mode and move the cursor one character to the right (if the line is not empty).
- `A` — enter Insert mode at the end of the current line.
- `I` — enter Insert mode at the beginning of the current line.
- `o` — insert an empty line below, move to it, and enter Insert mode.
- `O` — insert an empty line above, move to it, and enter Insert mode.
- `h` / Left arrow — move left.
- `j` / Down arrow — move down.
- `k` / Up arrow — move up.
- `l` / Right arrow — move right.
- `0` — move to the beginning of the line.
- `$` — move to the end of the line.
- `gg` — go to the beginning of the file.
- `G` — go to the last line of the file.
- `x` — delete the character under the cursor.
- `dd` — delete the current line.
- `D` — delete from the cursor to the end of the line.
- `:` — enter Command mode and clear `cmd_buf`.
- `Esc` — cancel an unfinished multi-key command (for example, after `d` or `g`).
- any other key — show its code in the status line (handy for debugging).

Simple multi-key commands are supported: `dd` and `gg`.

### Insert mode

- `Esc` — return to Normal mode (and move the cursor one character left, Vim-style).
- `Enter` (`13` or `10`) — new line.
- `Backspace` (`8` or `127`) — delete to the left.
- Arrow keys — move the cursor.
- Printable ASCII characters (`32..126`) — insert a character.

### Command mode

- `Esc` — cancel the command and return to Normal mode.
- `Enter` — execute the command.
- `Backspace` — delete the last command character; if the command buffer is already empty, return to Normal mode.
- Printable ASCII characters (`32..126`) — append to the command.

### Tabs

A tab bar is shown at the top (the active tab is highlighted).

- `Ctrl+T` — previous tab (left)
- `Ctrl+Y` — next tab (right)
- `Ctrl+Q` — close current tab

These shortcuts work in any mode.

### Quick reference

| Action | Keys / command |
|---|---|
| Enter insert mode | `i`, `a`, `A`, `I`, `o`, `O` |
| Back to normal | `Esc` |
| Left/down/up/right | `h` / `j` / `k` / `l` or arrows |
| Start/end of line | `0` / `$` |
| Start/end of file | `gg` / `G` |
| Delete character | `x` |
| Delete line | `dd` |
| Delete to end of line | `D` |
| Command mode | `:` |
| Previous tab | `Ctrl+T` |
| Next tab | `Ctrl+Y` |
| Close tab | `Ctrl+Q` |
| Save | `:w` |
| Save as | `:w filename.txt` |
| Quit | `:q` |
| Quit without saving | `:q!` |
| Save and quit | `:wq` or `:x` |
| Open file | `:e file.txt` |
| Reload file | `:e!` |
| New empty buffer | `:enew` / `:enew!` |
| New tab | `:tabnew [file]` |
| Next/prev tab | `:tabnext` / `:tabprev` |
| Close tab | `:tabclose` |
| Go to line | `:12` / `:$` |
| Syntax | `:syntax on/off/reload` |
| Help | `:help` |
| About | `:version` / `:about` |

## Commands

Supported commands in Command mode:

| Command | Action |
|---|---|
| `q` | Quit if there are no unsaved changes. Otherwise show a warning. |
| `q!` | Quit without saving. |
| `w` | Save to the current `filename`. |
| `w!` | Same as `w` (force write). |
| `w <name>` | Set the filename and save. |
| `wq` / `x` | Save and quit (quits only if saving succeeds). |
| `wq!` / `x!` | Force save and quit. |
| `e <path>` | Open a file (only if there are no unsaved changes). |
| `e!` | Reload the current file from disk, discarding changes. |
| `e! <path>` | Open another file, discarding unsaved changes. |
| `enew` | Open a new empty buffer (only if there are no unsaved changes). |
| `enew!` | Open a new empty buffer, discarding changes. |
| `tabnew [path]` | Open a new tab (empty or with a file). |
| `tabnext` / `tabn` | Go to the next tab. |
| `tabprev` / `tabp` | Go to the previous tab. |
| `tabclose` / `tabc` | Close the current tab. |
| `:<number>` | Jump to line `<number>` (for example, `:12`). |
| `:$` | Jump to the last line of the file. |
| `syntax` | Show syntax highlighting status. |
| `syntax on` | Enable syntax highlighting for the current file. |
| `syntax off` | Disable syntax highlighting. |
| `syntax reload` | Reload syntax rules for the current file. |
| `help` | Show a short command hint. |
| `version` / `about` | Show info about Vim-. |

Any other non-empty command produces `Not an editor command: ...`.

After execution, the command clears `cmd_buf`, returns to Normal mode, and clamps the cursor.

## Syntax highlighting

Vim- supports simple keyword-based syntax highlighting.

### How it works

- There is a `syntax/` folder next to the executable (or in the project folder).
- Inside it there are JSON files named by extension: `cpp.json`, `py.json`, `js.json`, etc.
- When a file is opened, Vim- takes its extension (for example `.cpp`) and tries to load `syntax/cpp.json`.

The highlighting is simple: tokens/words are matched against JSON lists. This is not a real language parser.

### JSON format

```json
{
  "orange": ["int", "short", "auto"],
  "magenta": ["if", "else", "return"],
  "green": ["true", "false"],
  "numbers": "bright_yellow",
  "strings": "green",
  "chars": "green"
}
```

Supported fields:

- Regular keys (`"red"`, `"green"`, `"orange"`, `"blue"`, `"magenta"`, `"cyan"`, `"yellow"`, `"gray"`, `"white"`, `"bright_*"`, etc.) — color for a list of keywords.
- `"numbers"` (aliases: `"numbs"`, `"nums"`, `"number"`) — color for numbers.
- `"strings"` (aliases: `"string"`, `"quotes"`, `"quote"`) — color for `"..."` strings.
- `"chars"` (aliases: `"char"`) — color for `'...'` char literals.

### Available formats

There is already a set of files for common languages/extensions (28+ files), for example:

`c, cpp, h, hpp, cs, fab, py, js, ts, jsx, tsx, java, go, rs, lua, php, rb, kt, swift, sql, html, css, json, yaml, yml, toml, sh, bash, zsh, ps1, bat, md, xml, ini, conf, env, vue, scss, sass, less, dart, zig, hs, scala` (and so on).

Adding your own format is easy: put `<ext>.json` into `syntax/`.

## Install scripts

The repository includes:
- `install.ps1` — installer for Windows (PowerShell)
- `install.sh` — installer for Linux

What they do:
- create a `vimm` folder in the user's home directory (`C:\Users\<you>\vimm` or `~/vimm`);
- download the `vimm`/`vimm.exe` binary from GitHub Releases (`latest`);
- download syntax files from the repository `syntax/` folder into `~/vimm/syntax`;
- add the `vimm` folder to the user's `PATH`.

## Limitations and notes

- This is a joke project, not a production editor.
- One buffer per tab, no splits/windows (but tabs are supported).
- No undo/redo, search, selection, autocomplete, or other grown-up features.
- Syntax highlighting is simple: word/token based, not a full language parser.
- Input is mostly designed for printable ASCII characters.
- The `Delete` key code (`1004`) is defined in `tty_read_key()` but is not handled separately in `Editor.handle_key()`.
- The native implementation targets Windows console (and also contains a Unix-like branch in source).
- If the terminal looks weird after a crashy run — the normal path uses `try/finally` and tries to restore it.
