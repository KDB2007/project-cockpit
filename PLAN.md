# Project Cockpit — Project Plan

- **Status:** planned, not built
- **Folder:** `Programming/Project Cockpit/`
- **Platform:** macOS on Apple Silicon (this Mac)
- **Language:** Blood 0.0.19 (pre-alpha). Pin this version.
- **Purpose:** one small desktop tool to see, understand, and open all of your project folders.
- **Second purpose:** a real, useful test of how good Blood is for a native desktop tool.

---

## 1. The problem

You have many project folders (stockfish, blood, app, TACT Platform, TACT v1, Portfolio versions, etc.).
To remember what each folder is, you open Finder, a terminal, an editor, and maybe a browser.
Each folder has different facts: unknown language, unknown run command, unknown git state.

**Goal:** one native window that answers these in one view:

1. What projects do I have?
2. What is each one (language, kind)?
3. When did I last touch it?
4. What is its git state?
5. How do I run or open it?

---

## 2. Scope

### In scope (v1)

- Pick one root folder to scan. Default suggestion: `~/Downloads/Work/Programming`.
- Scan folders (limited depth) and find projects by marker files.
- Store scan results in a local SQLite file.
- One desktop window with two panes:
  - **Left:** filter box + list of projects (name, kind, last change).
  - **Right:** details of the selected project + action buttons.
- Actions:
  - Open in Finder.
  - Open in Terminal (at the project folder).
  - Open in editor (configurable app name, default to try `Cursor`, then `Visual Studio Code`, then fall back to Finder).
  - Copy path to clipboard.
- Rescan button and change-root action.
- Plain error states: "Folder not found", "Scan failed: permission denied".

### Out of scope (v1, maybe later)

- Starting or stopping dev servers.
- Deleting or moving files.
- Running git changes (commit, push, branch).
- Editing code.
- Watching folders live.
- Windows or Linux builds.

---

## 3. Daily flow

1. Open the app.
2. It loads the last scan from SQLite and shows the project list at once.
3. If the database is empty or stale, it runs a scan in the background and fills the list.
4. You type in the filter box to find a project.
5. You click a project. The right pane shows facts and run commands found in config files.
6. You press **Terminal** or **Finder** or **Editor**, and the app opens it at that folder.
7. **Rescan** updates the list when folders change.

---

## 4. What counts as a project (detection rules)

A folder is a project if one of these markers exists in it (case 1 only for `.git`):

| Marker | Kind shown | Extra data to read |
|---|---|---|
| `.git` (dir or file) | Git repo | branch from `.git/HEAD`, dirty flag (optional v1: skip if slow), remote from `.git/config` |
| `package.json` | Node / Web | name, scripts (run commands) |
| `Cargo.toml` | Rust | package name |
| `go.mod` | Go | module name |
| `pyproject.toml` / `requirements.txt` / `setup.py` | Python | name if easy |
| `package.blood` | Blood | package name |
| `*.xcodeproj` / `Package.swift` | Swift / Xcode | name |
| `deno.json` / `bun.lockb` with no package.json | Bun / Deno | name |

A project with more than one marker gets all kinds, e.g. `Node / Web + Git repo`.

### Scan rules

- Root folder chosen by the user; depth limit 3 by default (root = 0).
- Skip these folder names always: `node_modules`, `.git`, `target`, `build`, `dist`, `.next`, `.venv`, `venv`, `Pods`, `DerivedData`, `.DS_Store`.
- Do not follow symlinks.
- A folder that is found as a project is recorded, but the scan still looks one or two levels inside for nested projects (monorepos).
- More than N projects (default 500) stops the scan with a clear message.
- A folder that fails to read (permissions) is skipped and counted in "skipped" in the status line.

---

## 5. Data model (SQLite)

File: `~/Library/Application Support/ProjectCockpit/cockpit.db` (create folder if missing).
Use `bsqlite` package (SQLite 3 written in Blood).

```sql
CREATE TABLE IF NOT EXISTS settings (
    key   TEXT PRIMARY KEY,
    value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS scan_runs (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    root        TEXT NOT NULL,
    started_at  TEXT NOT NULL,      -- ISO 8601 UTC
    ended_at    TEXT,
    found       INTEGER NOT NULL DEFAULT 0,
    skipped     INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS projects (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    path       TEXT NOT NULL UNIQUE,
    name       TEXT NOT NULL,
    kinds      TEXT NOT NULL,       -- comma list, e.g. "node,git"
    size_bytes INTEGER NOT NULL DEFAULT 0,  -- optional in v1
    modified_at TEXT,               -- newest mtime of marker files, ISO 8601 UTC
    git_branch TEXT,
    run_cmds   TEXT NOT NULL DEFAULT '',  -- JSON array of {label, cmd, source}
    pinned     INTEGER NOT NULL DEFAULT 0,
    notes      TEXT NOT NULL DEFAULT '',
    last_seen_run INTEGER             -- scan_runs.id
);
```

Settings keys:
- `root` — scanned folder.
- `editor` — editor app name for `open -a`.
- `depth` — scan depth (default `3`).
- `last_scan_at` — ISO 8601 UTC.

Design rules:
- A rescan updates existing rows by `path`. Projects that vanished in the scan are deleted from the table (not from disk).
- All writes in the SQLite open/close of the app, or one short transaction per scan.
- The database never stores file contents.

---

## 6. Tech design (Blood)

### Packages (to add with `blood pkg add`)

| Package | Why | Manifest lines the tool asked for |
|---|---|---|
| `ui` | native GUI | `Dep { name: "ui", source: .Blood, allow_ffi: true, allow_callbacks: ["blood_ui_live_relayout_cb"] }` |
| `ui.app` | `ui.app.run` one-window loop | `Dep { name: "ui.app", source: .Blood, allow_ffi: true }` + grant for `ui` via `ui.app` |
| `bsqlite` | SQLite file storage | `Dep { name: "bsqlite", source: .Blood, caps: [.Clock, .Fs, .Stdio] }` |

Note: `blood pkg add` prints the exact manifest and grant lines. Paste those, then run `blood pkg lock`.

### File layout

```
Project Cockpit/
  PLAN.md              this file
  README.md            how to run (later)
  package.blood        manifest + deps + grants
  package.lock         pinned deps
  main.blood           entry: cockpit.main, provides services, runs ui.app.run
  app.blood            State, Msg, draw(state, view), on(state, msg, cmds)
  model.blood          Project, Kind, RunCmd, ScanResult types + helpers
  scan.blood           folder walking, marker detection, parsing package.json / Cargo.toml, git HEAD read
  db.blood             open DB, create tables, load/save settings, projects, scan runs
  actions.blood        open in Finder / Terminal / editor, clipboard
  scan_tests.blood     tests for detection and parsing on MemFs
  db_tests.blood       tests for SQL round trips on in-memory SQLite
  app_tests.blood      headless UI + state flow tests
```

Keep `main.blood` tiny. Put all logic in testable modules.

### Service needs (capabilities to declare)

- `std.sys.Fs` — scan, read markers, read git HEAD, create DB folder.
- `std.sys.Env` — home folder (`HOME`), app support path.
- `std.sys.Clock` — timestamps (or `std.time` as used by guides).
- `std.sys.Stdio` — bsqlite needs it.
- `std.sys.Process` (or the exact name the std guide gives) — run `open` to launch Finder, Terminal, editor.
- UI: `ui.WindowHost` provided at the root for `ui.app.run`.

Every helper that touches these gets `needs { ... }` in its signature. Tests replace Fs with MemFs and SQLite with a memory DB.

### Window and UI plan

One dark window, default size about 1000 x 640, resizable.

```
+--------------------------------------------------------------+
| Root: ~/Downloads/Work/Programming      [Choose] [Rescan]    |
+--------------------------+-----------------------------------+
| [ filter project...    ] |  TACT Platform                    |
|                          |  /Users/.../TACT Platform         |
| > TACT Platform          |  Kind: Node / Web, Git repo       |
|   TACT v1                |  Modified: 2026-12-11             |
|   stockfish              |  Git branch: main                 |
|   stockfish/app          |  Run commands:                    |
|   blood                  |    dev   -> npm run dev           |
|   Portfolio v3           |  [ Finder ] [ Terminal ] [ Editor ]|
|   ...                    |  [ Copy path ]                    |
|                          |  Notes: [ editable text later ]   |
+--------------------------+-----------------------------------+
| 12 projects · scanned 2 min ago · 1 skipped                  |
+--------------------------------------------------------------+
```

UI rules:
- The list is keyboard friendly: up/down selects, typing in the filter box narrows the list. Click also works.
- The filter matches name and path, case-insensitive.
- Long paths show the tail.
- Empty states: "No projects found in this folder" and "Scanning...".
- Use `ui.kit` where possible. Avoid canvas strokes on this version if the known web/canvas gaps apply; desktop main drawing uses text, boxes, buttons, fields.

### Message and state design (v1)

- `State`: list of projects, selected id, filter text, root path, status text, scan state (Idle / Scanning / Error).
- `Msg`: `Select(id)`, `FilterChanged(text)`, `Rescan`, `ChooseRoot`, `Action(ActionKind)`, `ScanDone(result)`, `ScanFailed(text)`.
- `draw` and `on` stay small. Scanning must not block the first frame: start scan after the window opens (task) and send `ScanDone` when done.

### Actions (macOS)

- **Finder:** `open <path>` or `open -R <path>` (reveal). Use `open -R` to reveal the folder in its parent.
- **Terminal:** `open -a Terminal <path>`.
- **Editor:** `open -a "<editor>" <path>`; if that fails, open Finder and show a word in the status bar.
- **Copy path:** clipboard function from std/ui if present; else skip for v1 and show path selectable text. (Check exact API before coding.)
- The app does not run project code in v1. It only opens apps at the folder.

### Error handling

- Never panic on a bad folder: show status text and keep the list.
- A scan error is one line of plain text in the status bar.
- A failed action shows "Could not open Terminal" in the status bar.
- Use `fails { ... }` types in scan/db; map errors to `Msg` at the boundary.

---

## 7. Milestones (weekend build)

| # | Step | Done when |
|---|---|---|
| M0 | Manifest + deps + sample window | `blood check` passes; window opens with "Project Cockpit" |
| M1 | Scan core | `scan` finds projects in a test folder; unit tests pass on MemFs |
| M2 | SQLite store | schema created; save + load round trip passes in tests |
| M3 | List screen | opens fast from DB; shows projects; filter works; scan fills list |
| M4 | Detail + actions | select a project, see facts, Finder/Terminal/editor open |
| M5 | Polish | rescan, choose root, empty/error states, README, run command |

Each milestone ends with `blood check` and `blood test`.
Final check: `blood build cockpit.main -o ...` and run the binary by hand.

---

## 8. Definition of done (v1)

- The app opens as a normal macOS window from one command.
- It scans `~/Downloads/Work/Programming` and lists at least 8 real projects correctly.
- It stores data in one SQLite file and reloads it on restart.
- Filter and select work with mouse and keyboard.
- Finder, Terminal, and Editor buttons open the right folder.
- Rescan reflects a new folder without restart.
- Tests exist for detection, parsing, and DB round trip, and they pass.
- `blood check` and `blood test` pass.

---

## 9. Risks and open questions

1. **`ui` on this Mac:** needs Xcode CLT 16.3+ and GPU libs. This Mac has full Xcode and Apple clang 21, so likely fine. Check early with M0.
2. **Process spawn in std:** need the exact API and effect name for running `open`. Check with `blood guide` / `blood map` before M4. If process spawn is blocked, v1 fallback: show the command and copy it to clipboard.
3. **Clipboard API:** not confirmed in the guides. Check before promising "Copy path".
4. **Folder permissions (TCC):** scanning Downloads/Desktop/Documents can trigger a macOS permission prompt. Handle "permission denied" as skipped, and tell the user in the status bar.
5. **Big folders:** depth limit and skip list keep scans fast. Never walk `node_modules` or `target`.
6. **Blood pre-alpha:** compiler API and std may change. Pin 0.0.19 in `package.lock`; note the version in README.
7. **Git dirty state:** running `git status` per project is slow. For v1 read `.git/HEAD` only; dirty state later.
8. **Space in path:** the project folder name "Project Cockpit" has a space. Quote paths in all shell commands.

---

## 10. Test plan

- **scan_tests.blood:** fake tree with markers: `.git/HEAD` file, `package.json` with scripts, `Cargo.toml`, `package.blood`, an empty folder, a folder inside `node_modules` (must be skipped). Check kinds, names, run commands, skip counts.
- **parse tests:** package.json scripts (name + script), malformed JSON gives no commands, missing file gives empty list.
- **db_tests.blood:** create schema, insert two projects, update one, delete one, reload; settings get/set; Unicode path.
- **app_tests.blood:** filter narrows list, selection stays valid, empty result state, error status set from `ScanFailed`.
- **Manual:** run on the real Programming folder. Check 8+ projects look right. Trigger actions on one project.

---

## 11. What to measure (Blood test)

After v1 works, write the real numbers in this folder:

- Time to first window open.
- Scan time for the Programming folder (N projects).
- DB size.
- Binary size.
- `blood check` time after a one-line edit.
- `blood test` time.
- Lines of code per module.
- Things that were easy vs hard in Blood, in one short list.

This gives a fair answer to "how good is Blood for a small desktop tool" from a real project.

---

## 12. Current state

- Blood 0.0.19 is installed at `~/.blood/bin/blood`.
- The starter Blood package (`package.blood`, `main.blood`, `AGENTS.md`, `.gitignore`, `.gitattributes`) is in this folder. It has only the default `greet` sample code.
- No feature code has been written yet. The build starts at M0.
