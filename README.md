# Project Cockpit

One native macOS window that lists every project folder under a root folder.
For each project it shows the kind, the git branch, the last change date and
the run commands found in config files. It opens a folder in Finder or in
Terminal.

Written in Blood 0.0.19, with the `ui` packages.

## Build and run

```sh
~/.blood/bin/blood build cockpit.main -o ./cockpit
./cockpit
```

## Use

The home page shows four counts, four projects (pinned first, then the newest)
and a chart of your commits over time.

**Pick up where you left off** shows the project you worked on last, with its
git status, last commit and your note. **Resume** opens it in your editor and
runs its `dev`, `start` or first command.

"Worked on" means your latest commit or uncommitted edit, or the newest file
when a project has neither. "Active", the card order and the Activity page use
the same date.

The chart counts commits of the last year on any local branch, by the emails and
names git is configured with. Add other emails under Settings, then Rescan.

- **Search** narrows the projects by name or path, ignoring case.
- Click a card to open its details panel. **View all** lists every project, as a grid or a
  list, with All, Pinned and Recent filters.
- **Run** in the details panel starts that command in a new Terminal window.
  The first time, macOS asks whether Cockpit may control Terminal. Only
  commands made of plain characters are run, and npm scripts use pnpm, yarn or
  bun when the folder has that lock file.
- The editor button opens the folder in VS Code, Cursor or another installed
  editor. Pick one under Settings.
- **Terminal** or **Enter** opens Terminal at the selected folder.
- The panel also has notes, pin, Finder and the git status.
- **Needs Attention** counts repositories with uncommitted or unpushed work.
  Click it to list them. Git is read after the window opens, and again on
  **Rescan**. It does not fetch, so "behind" is as of your last fetch.
- **1D** to **1Y** set the range of the chart.
- **Up** and **Down** move the selection, **⌘K** opens search, **Esc** closes a
  panel.
- **Rescan** scans the root folder again. **Choose root** is under Settings.

A project is shown as Active when its folder changed in the last 30 days.

## The Mac app

```bash
sh packaging/package.sh
```

This makes `dist/Project Cockpit.app` and `dist/ProjectCockpit-0.1.0.dmg`. Open
the DMG and drag the app to Applications. It needs an Apple silicon Mac on
macOS 15 or later.

The app is signed only on this Mac and is not notarised, so another Mac blocks it
until you allow it under System Settings, Privacy & Security.

## Fonts

The app uses Geist and Geist Mono from `fonts/` (SIL Open Font License, see
`fonts/OFL.txt`). It looks in `./fonts`, then beside the program, then in
`~/Library/Application Support/ProjectCockpit/fonts`. Without them it uses the
system fonts.

## Where the data lives

```
~/Library/Application Support/ProjectCockpit/cockpit.json
```

One JSON file holds the root folder, the last scan result, and your pins and
notes. A rescan replaces the project list and keeps pins and notes by path,
also for folders it does not find, such as after choosing another root. If the
file cannot be read as valid data, the app copies it to `cockpit.json.bad` (or
`.bad.1` and so on) before writing a new one.

## Scan rules

- Root folder depth 0, then 3 levels below it.
- Never walks `node_modules`, `.git`, `target`, `build`, `dist`, `.next`,
  `.venv`, `venv`, `Pods`, `DerivedData`.
- A folder is a project when it holds a marker: `.git`, `package.json`,
  `Cargo.toml`, `go.mod`, `package.blood`, `pyproject.toml`,
  `requirements.txt`, `setup.py`, `Package.swift`, `*.xcodeproj`, `deno.json`
  or `bun.lockb`.
- Stops at 500 projects and counts folders it cannot read as "skipped".

## Tests

```sh
~/.blood/bin/blood check
~/.blood/bin/blood test
```

The tests use `MemFs`, so they never touch your files.

## Files

| File | What it holds |
|---|---|
| `main.blood` | the entry point: provides services and runs the window |
| `app.blood` | state, messages and the update handler |
| `draw.blood` | styles, pages and panels |
| `art.blood` | canvas drawings: the chart, the pulse line, the mark |
| `fonts.blood` | finds the Geist files and picks the faces |
| `insights.blood` | the counts behind the home page |
| `screen.blood` | filter and selection helpers |
| `model.blood` | `Project`, `Kind`, `RunCmd`, `ScanResult` |
| `scan.blood` | folder walk, marker detection, parsing |
| `store.blood` | the JSON file: save, load, pins and notes |
| `actions.blood` | Finder, Terminal and the folder picker |
| `launch.blood` | run commands and editors |
| `git.blood` | git status and the last commit |
| `commits.blood` | which commits are yours, counted over time |
| `activity.blood` | when you last worked on each project |
| `*_tests.blood` | tests for scan, store and screen |
