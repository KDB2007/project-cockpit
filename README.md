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

- **Filter** narrows the list by name or path, ignoring case.
- Click a row, or press **Up** and **Down**, to select a project.
- **Finder** opens the selected folder in Finder.
- **Terminal** opens a Terminal window at the selected folder. **Enter** does
  the same.
- **Pin** marks a project with a star. **Notes** keeps a short text for it.
  Pins and notes stay after a rescan.
- **Rescan** scans the root folder again.
- **Choose root** picks a different folder to scan.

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
| `app.blood` | state, messages, drawing and the update handler |
| `screen.blood` | filter and selection helpers |
| `model.blood` | `Project`, `Kind`, `RunCmd`, `ScanResult` |
| `scan.blood` | folder walk, marker detection, parsing |
| `store.blood` | the JSON file: save, load, pins and notes |
| `actions.blood` | Finder, Terminal and the folder picker |
| `*_tests.blood` | tests for scan, store and screen |
