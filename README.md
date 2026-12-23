# Project Cockpit

One native macOS window that lists every project folder under a root folder.
For each project it shows the kind, the git branch, the last change date and
the run commands found in config files. It opens a folder in Finder or in
Terminal.

Written in Blood 0.0.19, with the `ui` packages.

## Install

For Macs with Apple silicon (M1 or later) on macOS 15 or later.

1. Download the `.dmg` from the
   [latest release](https://github.com/KDB2007/project-cockpit/releases/latest).
2. Open it and drag **Project Cockpit** onto **Applications**.
3. Open the app. macOS says it cannot verify it, because it is not notarised by
   Apple. Press **Done**, not **Move to Bin**.
4. Go to **System Settings > Privacy & Security**, scroll down and press
   **Open Anyway** next to the Project Cockpit message. Confirm with your
   password. You only do this once.
5. Choose the folder that holds your projects.

If there is no **Open Anyway** button, run this in Terminal and open the app
again:

```sh
xattr -dr com.apple.quarantine "/Applications/Project Cockpit.app"
```

The git features need Apple's command line tools. If macOS offers to install
them, accept, or run `xcode-select --install`.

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
- The details panel has three tabs:
  - **Overview:** notes, pin, editor, Terminal, Finder, **Copy path** and
    **Open on GitHub**.
  - **Git:** changed files, the last five commits (marked when not pushed),
    what the remote has that you lack, and **Fetch**, **Pull** and **Push**.
    Pull only fast-forwards, Push asks twice and never forces, and both are
    hidden when the two histories have split. They run in Terminal; press
    **Refresh** afterwards.
  - **Run:** every command found, including build and test.
- **Run** in the details panel starts that command in a new Terminal window.
  The first time, macOS asks whether Cockpit may control Terminal. Only
  commands made of plain characters are run, and npm scripts use pnpm, yarn or
  bun when the folder has that lock file.
- The editor button opens the folder in VS Code, Cursor or another installed
  editor. Pick one under Settings.
- **Terminal** or **Enter** opens Terminal at the selected folder.
- The panel also has notes, pin, Finder and the git status.
- **Unsaved work** counts repositories with uncommitted or unpushed work.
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

The app is signed only on the Mac that builds it and is not notarised. See
[Install](#install) for how to open a downloaded copy.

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
| `repo.blood` | what the Git tab shows |
| `commits.blood` | which commits are yours, counted over time |
| `activity.blood` | when you last worked on each project |
| `*_tests.blood` | tests for scan, store and screen |
