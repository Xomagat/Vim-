# Vim- — Documentation (EN)

> This is a joke project. The docs are real, the seriousness is not.

Vim- is a tiny terminal text editor written in FAB# with a small native C++ layer. It can open a file, edit text in three modes, save changes, and quit. A lot is missing for now — but for a joke project, that's enough.

Russian version: [DOC-RU.md](DOC-RU.md)

## Contents

- [Overview](#overview)
- [Project structure](#project-structure)
- [How it runs](#how-it-runs)
- [Entry point: `main.fab`](#entry-point-mainfab)
- [Native terminal layer: `src/tty.fab` and `src/tty.cpp`](#native-terminal-layer-srcttyfab-and-srcttycpp)
- [Editor: `src/Editor.fab`](#editor-srceditorfab)
  - [`Mode` enum](#mode-enum)
  - [`Editor` class](#editor-class)
  - [Fields](#fields)
  - [Methods](#methods)
- [Controls and commands](#controls-and-commands)
- [Build and checks](#build-and-checks)
- [Limitations and notes](#limitations-and-notes)

## Overview

Vim- is a minimalist Vim-flavored toy editor:
- it has **NORMAL / INSERT / COMMAND** modes;
- text is stored as a list of strings (`list<string>`);
- the screen is rendered manually using ANSI escape sequences;
- the terminal is switched to raw mode through native C++ functions;
- input is read key by key.

The project is intentionally small. It's not an "editor framework", just a fun little hack.

## Project structure

```text
Vim-/
├── main.fab           # Entry point
├── README.md          # Short description
├── DOC-RU.md          # Detailed docs (Russian)
├── DOC-EN.md          # Detailed docs (this file)
├── logo.png           # Logo (added manually)
├── src/
│   ├── Editor.fab     # Editor logic
│   ├── tty.fab        # Native terminal function declarations
│   └── tty.cpp        # Native terminal function implementation
└── bin/
    ├── vimm.exe       # Prebuilt binary
    └── tty.o          # Object file
```

## How it runs

When you run `vimm.exe` (or a build you made), you can pass a file path:

```bash
bin\vimm.exe path\to\file.txt
```

If no argument is passed, Vim- opens an empty buffer named `[No Name]`.

## Entry point: `main.fab`

File: `main.fab`

### `define main(list<string> args) -> int`

The program's main function.

What it does:
1. Prepares an `esc` string (ESC character, `27`) for ANSI sequences.
2. Reads the target file path from args: `args[1]` if present, otherwise an empty string.
3. Creates the editor object: `Editor ed = new Editor(target)`.
4. Switches the terminal to the alternate screen buffer (`ESC[?1049h`) so the editor doesn't mess up the main screen.
5. Enables raw mode via `tty_enable_raw()`.
6. While `ed.running == true`, it loops:
   - `ed.render()` — draw the screen;
   - `tty_read_key()` — read a key;
   - `ed.handle_key(k)` — handle it.
7. In a `finally` block it always:
   - returns to the normal screen (`ESC[?1049l`);
   - shows the cursor (`ESC[?25h`);
   - disables raw mode (`tty_disable_raw()`).
8. Deletes the editor object and returns `0`.

The `try/finally` is there so the terminal is restored even if something goes wrong.

## Native terminal layer: `src/tty.fab` and `src/tty.cpp`

### Declarations in `src/tty.fab`

```fab
native define tty_enable_raw() -> void;
native define tty_disable_raw() -> void;
native define tty_read_key() -> int;
native define tty_rows() -> int;
native define tty_cols() -> int;
```

This is the bridge between FAB# code and C++.

### Function details

#### `tty_enable_raw() -> void`
Switches the terminal into raw mode.

- **Windows** (`_WIN32`): reads current console modes, disables normal input processing (`ENABLE_EXTENDED_FLAGS`), and enables virtual terminal ANSI processing on output (`ENABLE_VIRTUAL_TERMINAL_PROCESSING`).
- **Linux/Unix**: uses `termios` to disable echo, canonical mode, signals, and other input processing so keypresses are delivered directly.

#### `tty_disable_raw() -> void`
Restores the terminal to its original state.

- **Windows**: restores saved `orig_in_mode` and `orig_out_mode`.
- **Linux/Unix**: restores saved `orig_termios`.

#### `tty_read_key() -> int`
Reads one key and returns its code.

Regular characters are returned as their numeric code. Special keys are normalized to `1000+` codes:

| Key | Code |
|---|---:|
| Up arrow | `1000` |
| Down arrow | `1001` |
| Left arrow | `1002` |
| Right arrow | `1003` |
| Delete (Windows) | `1004` |

Also:
- on Unix, an incomplete escape sequence falls back to `27` (Esc);
- if a read fails, it returns `0`.

#### `tty_rows() -> int`
Returns the current terminal height (rows).
If the size cannot be detected, it falls back to `24`.

#### `tty_cols() -> int`
Returns the current terminal width (columns).
If the size cannot be detected, it falls back to `80`.

## Editor: `src/Editor.fab`

File: `src/Editor.fab`

This is where almost all Vim- logic lives.

### `Mode` enum

```fab
enum Mode {
    Normal,
    Insert,
    Command
}
```

- `Normal` — navigation and single-key actions.
- `Insert` — text input.
- `Command` — command-line input after `:`.

### `Editor` class

`class Editor` stores buffer/cursor/screen state and contains rendering and input handling logic.

### Fields

| Field | Type | Purpose |
|---|---|---|
| `lines` | `list<string>` | Text buffer lines. Always contains at least one line. |
| `cx` | `int` | Cursor column (character index in the current line). |
| `cy` | `int` | Cursor row (line index in the buffer). |
| `row_off` | `int` | Vertical scroll offset (which buffer line is at the top of the screen). |
| `screen_rows` | `int` | Current terminal height. Updated during render. |
| `screen_cols` | `int` | Current terminal width. Updated during render. |
| `mode` | `Mode` | Current editor mode. |
| `filename` | `string` | Current file path/name. Empty string means an unnamed buffer. |
| `cmd_buf` | `string` | Command-line input buffer (text after `:`). |
| `status_msg` | `string` | Status line message. |
| `esc` | `string` | ESC character used for ANSI sequences. |
| `dirty` | `bool` | Whether the buffer has unsaved changes. |
| `running` | `bool` | Main loop flag. When `false`, the program exits. |

### Methods

#### `Editor(string path)` (constructor)
Creates the editor and loads a file.

Behavior:
- stores the ESC character in `esc`;
- stores the path in `filename`;
- if the path is not empty and the file exists (`file_exists(path)`), loads lines via `file_lines(path)`;
- if the buffer is empty, appends one empty line (`""`) so the buffer is always editable.

#### `clamp_cursor()`
Normalizes cursor position so it stays within valid buffer bounds.

Logic:
- clamps `cy` to `[0, lines.length() - 1]`;
- max `cx` depends on mode:
  - in `Insert`, the cursor may sit *after* the last character (`line_len`);
  - in `Normal`, it may sit *on* the last character (`line_len - 1`), or `0` for an empty line;
- if `cx` is below `0`, it is set to `0`.

This prevents invalid positions after movement, deletions, or mode changes.

#### `scroll()`
Adjusts `row_off` so the current line (`cy`) is visible.

- `text_rows = screen_rows - 2` (one line for status bar, one for command/message line).
- scrolls up when the cursor is above the visible area;
- scrolls down when the cursor is below the visible area.

#### `render()`
Renders the whole editor UI.

Step by step:
1. Updates screen size (`tty_rows()`, `tty_cols()`).
2. Calls `scroll()`.
3. Builds the frame in a `strbuf` (to write it in one go).
4. Hides the cursor and moves it home (`ESC[?25l`, `ESC[H`).
5. Draws text rows:
   - if a buffer line is visible, prints it (truncated to screen width);
   - if past the buffer, prints a blue `~` like Vim.
6. Draws an inverted status bar (`ESC[7m`): mode/file/`[+]` on the left, `row:col` on the right.
7. Draws the bottom line:
   - in Command mode shows `:` plus `cmd_buf`;
   - otherwise shows `status_msg`.
8. Positions the cursor:
   - in text, based on `cx/cy` and scroll offset;
   - in Command mode, at the end of the command input.
9. Shows the cursor (`ESC[?25h`), writes the buffer, flushes output, and frees the `strbuf`.

#### `insert_char(char c)`
Inserts a character at the current cursor position (Insert mode).

- splits the current line into left/right parts;
- rebuilds the line with the new character;
- moves `cx` one step to the right;
- marks the buffer as dirty (`dirty = true`).

#### `insert_newline()`
Splits the current line at the cursor and inserts a new line.

- keeps the left part on the current line;
- moves the right part to a new line below;
- moves cursor to the start of the new line (`cy++`, `cx = 0`);
- marks the buffer as dirty.

#### `backspace()`
Handles Backspace.

Two cases:
- if the cursor is not at line start, deletes the character to the left;
- if the cursor is at line start and this is not the first line, joins the current line with the previous one and places the cursor at the join point.

When a real change happens, it sets `dirty = true`.

#### `delete_char_under()`
Deletes the character under the cursor (`x` in NORMAL mode).

- does nothing on an empty line;
- otherwise removes the character at `cx`;
- marks the buffer as dirty;
- calls `clamp_cursor()`.

#### `save_file()`
Saves the buffer to disk.

Behavior:
- if `filename` is empty, writes an error to status and does not save;
- joins lines with `\n`;
- calls `file_write(filename, content)`;
- on success clears `dirty` and shows a message like `"name" NL written`;
- on failure shows `io_error()`.

#### `exec_command()`
Executes the command from `cmd_buf` (what the user typed after `:`).

Supported commands:

| Command | Action |
|---|---|
| `q` | Quit if there are no unsaved changes. Otherwise show a warning. |
| `q!` | Quit without saving. |
| `w` | Save to the current `filename`. |
| `w <name>` | Set filename and save. |
| `wq` | Save and quit (quits only if save succeeds). |
| `x` | Same as `wq`. |

Any other non-empty command produces `Not an editor command: ...`.

After execution it clears `cmd_buf`, returns to Normal mode, and clamps the cursor.

#### `handle_key(int key)`
Main input handler. Behavior depends on the current mode.

##### Normal mode
- `i` — enter Insert mode.
- `a` — enter Insert mode and move cursor one character right (if line is not empty).
- `o` — insert an empty line below, move to it, enter Insert mode.
- `x` — delete character under cursor.
- `:` — enter Command mode and clear `cmd_buf`.
- `h` / Left arrow — move left.
- `j` / Down arrow — move down.
- `k` / Up arrow — move up.
- `l` / Right arrow — move right.
- any other key — show its code in status (handy for debugging).

After Normal-mode handling, `clamp_cursor()` is called.

##### Insert mode
- `Esc` — return to Normal (and move cursor left by 1, Vim-style).
- `Enter` (`13` or `10`) — new line.
- `Backspace` (`8` or `127`) — delete left.
- Arrow keys — move cursor.
- Printable ASCII (`32..126`) — insert character.

##### Command mode
- `Esc` — cancel command, return to Normal.
- `Enter` — execute command.
- `Backspace` — delete last command character; if command buffer is already empty, return to Normal.
- Printable ASCII (`32..126`) — append to command.

## Controls and commands

### Quick reference

| Action | Keys / command |
|---|---|
| Enter insert mode | `i`, `a`, `o` |
| Back to normal | `Esc` |
| Left/down/up/right | `h` / `j` / `k` / `l` or arrows |
| Delete character | `x` |
| Command mode | `:` |
| Save | `:w` |
| Save as | `:w filename.txt` |
| Quit | `:q` |
| Quit without saving | `:q!` |
| Save and quit | `:wq` or `:x` |

## Build and checks

### Syntax check (FAB#)

```bash
fab --check main.fab
fab --check src/Editor.fab
fab --check src/tty.fab
```

`fab --check <file>` checks syntax without a full build.

### Full build

The project has a native part (`src/tty.cpp`), so a plain `fab` build is not enough by itself: the C++ functions must be compiled and linked separately.

The `bin/` folder already contains useful references:
- `bin/tty.o` — native object file;
- `bin/vimm.exe` — prebuilt binary.

Exact commands depend on your toolchain (C++ compiler and how you link it with FAB# build output).

## Limitations and notes

- This is a joke project, not a production editor.
- Single buffer, single file, no tabs.
- No undo/redo, search, selection, syntax highlighting, autocomplete, etc.
- Input is mostly designed for printable ASCII characters.
- The `Delete` key code (`1004`) is defined in `tty_read_key()` but is not handled separately in `Editor.handle_key()`.
- The native implementation targets Windows console (and also contains a Unix-like branch in source).
- If the terminal looks weird after a crashy run — the normal path uses `try/finally` and tries to restore it.