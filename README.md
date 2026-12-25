# Project Cockpit

**All your coding projects in one window.**

If you have dozens of project folders, it is easy to forget what each one is,
which one you were working on, and whether you ever saved your latest changes.
Project Cockpit looks through one folder on your Mac and shows you all of them,
so you can see where you stand and get back to work in one click.

Everything stays on your Mac. There is no account, no sign-up and no tracking.
The app goes online when you ask it to, for example to send your work to
GitHub. It also asks GitHub for the newest version number when it opens, without
sending anything about your projects. You can turn that off under **Settings**.

## What you can do with it

- **See every project** and what it is built with.
- **Pick up where you left off.** The app shows the project you worked on last
  and reopens it with one button.
- **Find unsaved work** before you lose it.
- **See how much you have been coding** on a simple chart.
- **Open a project** in your code editor, in Terminal or in Finder.
- **Start a project** without remembering the command for it.
- **Keep notes** on a project and pin the ones you care about.

## Install

You need a Mac with an Apple chip (M1 or newer) running macOS 15 or later. To
check, open the Apple menu and choose **About This Mac**.

1. Download the file ending in `.dmg` from the
   [latest release](https://github.com/KDB2007/project-cockpit/releases/latest).
2. Open the downloaded file.
3. Drag **Project Cockpit** onto the **Applications** folder.

### Opening it the first time

macOS will warn you that it cannot check the app. This happens because the app
is not registered with Apple, which costs money every year. You only need to do
this once:

1. Open **Project Cockpit**. When the warning appears, press **Done**. Do not
   press **Move to Bin**.
2. Open **System Settings** and choose **Privacy & Security**.
3. Scroll down until you see a message about Project Cockpit, and press
   **Open Anyway**.
4. Type your Mac password to confirm.

<details>
<summary>There is no "Open Anyway" button</summary>

Open the **Terminal** app, paste this line, press Return, then open Project
Cockpit again:

```sh
xattr -dr com.apple.quarantine "/Applications/Project Cockpit.app"
```

</details>

### Questions your Mac may ask

| The question | Why it asks | What to answer |
|---|---|---|
| Can Project Cockpit access a folder? | To find your projects | Allow |
| Can Project Cockpit control Terminal? | To start your projects for you | Allow |
| Install the command line developer tools? | These include Git, which tracks your changes | Install |

## Getting started

When you first open the app, press **Choose folder** and pick the folder where
you keep your code. The app looks up to three folders deep inside it. You can
change that under **Settings**.

You can choose a different folder later under **Settings**.

## The home screen

**The four numbers at the top**

| Number | What it means |
|---|---|
| Projects | How many projects were found |
| Active in 30 days | How many you worked on in the last month |
| With run commands | How many the app knows how to start |
| Unsaved work | How many have changes that are not saved or not uploaded. Click it to see them. |

**Pick up where you left off** shows your most recent project, with the last
thing you saved and your note. **Resume** opens it in your editor and starts it.
The line under the button tells you exactly what it will do.

**Your projects** lists four of them, with pinned ones first. Click one to see
more, or **View all** for the full list.

**Your commits** is a chart of your progress. A *commit* is one saved step in
your work. Each bar is a slice of time, and the newest is white. Use **1D** to
**1Y** to look back a day, a week, a month, three months or a year.

> Orange always means one thing: there is work here that could be lost.

## Looking inside a project

Click any project to open a panel with three tabs.

### Overview

Where the project lives, what it is built with and when you last worked on it.
From here you can open it, pin it, write a note, copy its location or visit its
page on GitHub.

### README

Shows the project's own notes as plain text, so you can remember what it was
for. Pictures and badges are left out.

### Git

*Git* is the tool that keeps the history of your code. This tab appears for
projects that use it.

You can see which files you have changed, your last five saved steps, and any
that exist online but not on your Mac.

| Button | What it does |
|---|---|
| Fetch | Downloads what is new on your branch. Your files do not change. |
| Pull | Brings the new work onto your Mac. It only does so when it cannot cause a conflict. |
| Push | Uploads your work. You press twice, so it cannot happen by accident. |
| Refresh | Reads the project again after one of the above finishes. |

**Fetch** and **Pull** run inside the app and tell you how it went. **Push**
opens a Terminal window so you can see what happens.

**Check online**, at the top of the project lists, asks which projects have
something new, in a few seconds. It downloads nothing. Projects you have
committed to are named; the others are counted. Press **Fetch** inside a project
to get its new commits. It runs only when you press it.

Sometimes your Mac and GitHub each have changes the other does not. The app
then hides **Pull** and **Push** and tells you, because someone needs to decide
how to combine them.

### Run

The commands found in the project, such as starting, building or testing it.
Press **Run** and it happens in a Terminal window.

> Running a project runs its code. Only run projects you trust.

## Activity

Your projects in the order you last worked on them. Click one to see what changed:

- files you have not committed yet;
- the last five commits, with who made each one and which files it touched.
  **Show more** brings older ones.

A folder without Git shows its most recently edited files instead. Click the row
again to close it.

## Keyboard shortcuts

| Keys | What happens |
|---|---|
| ⌘K | Search every project |
| ↑ ↓ | Move between projects, or between search results |
| Return | Open the highlighted search result. On the project lists, with nothing else open, open the selected project in Terminal |
| Esc | Close the panel or search |

Clicking outside the panel or search closes it too. Return does nothing while
you are typing in a text box or while the project panel is open.

## Settings

- **Scan root:** the folder the app looks in.
- **Editor:** which app opens your code, such as VS Code or Cursor.
- **Your commits:** the chart counts your own work, using the email Git knows
  you by. If you use other email addresses, add them here and press **Rescan**.

## Free up space

Old projects keep large folders that their tools can make again, such as
installed packages and build output. Open **Free up space** and press **Look for
space**. Folders appear as soon as they are found, marked **Measuring...**, then
get their size and move into order, largest first. Some then leave the list:
those under 10 MB and those Git keeps files in.

- Press **Move to Bin** twice to remove one. Nothing is chosen for you. The list
  holds still while a folder waits for its second press.
- They go to the Bin, so you can put them back. The space is freed when you
  empty it.
- A folder is only listed when the file needed to rebuild it is there. It can
  only be moved once it is measured and Git keeps no file inside it.
- For Python environments, packages you installed by hand and did not write into
  the project's requirements will not come back by themselves.

## Common questions

**A project is missing.** It may be deeper than the app looks (change that under
**Settings**), or the app may
not recognise what kind of project it is. Press **Rescan** after adding new
ones.

**The numbers look old.** When the app opens, it shows what it found last time,
then looks through your folder and asks Git again in the background. It also refreshes when you come back to the app. To check what is new online, press **Check online**.

**How do I update?** When a newer version is out, a **Download** button appears
at the bottom left. Download it and drag it onto **Applications**, replacing the
old one. Your pins and notes are kept.

**The chart is empty.** Git may not know your email yet. Add it under
**Settings**, then press **Rescan**.

**Does it change my projects?** No. It only reads them. Things change only when
you press **Run**, **Resume**, **Pull**, **Push** or **Move to Bin**, or open a project in another
app.

**Where are my notes kept?** In one file on your Mac:
`~/Library/Application Support/ProjectCockpit/cockpit.json`. Keep a copy of it
if your notes matter to you. If the file is ever damaged, the app saves a copy
of it ending in `.bad` before starting a new one.

**Is there a Windows version?** Not yet. It is planned.

## Why Blood?

Project Cockpit is written in Blood, a new programming language. It gave me:

- **Clear limits:** each function declares whether it can touch files or run
  other programs, and the compiler enforces it.
- **Safe testing:** tests can use a pretend file system, so your real files are
  not touched.
- **Early warnings:** mistakes such as forgetting to close something stop the
  build.
- **A small app:** one native program with no web browser packed inside.

The trade-off is that Blood is young, so some things took extra work.

### By the numbers

| | |
|---|---|
| Download size (`.dmg`) | 2.0 MB |
| Installed app | 3.2 MB |
| Outside packages | 3, all Blood's own interface packages |
| App code | about 5,600 lines of Blood |
| Automated tests | 107 |
| Folder scan, 79 projects | under 0.2 seconds |
| Git refresh, 40 repositories | a few seconds, in the background |

Timings are from one Apple silicon Mac and will vary with your projects.

---

## For developers

The app is written in Blood 0.0.22 with its `ui` packages.

```sh
~/.blood/bin/blood build cockpit.main -o ./cockpit   # build
./cockpit                                            # run
~/.blood/bin/blood check                             # check types
~/.blood/bin/blood test                              # run tests
sh packaging/package.sh                              # make the .app and .dmg in dist/
sh packaging/release.sh                              # publish a new version on GitHub
```

To publish a new version, raise the number in both `package.blood` and
`update.blood`, commit, push, then run `release.sh`. It runs the checks, builds
the `.dmg` and asks before publishing. Change `packaging/release-notes.md` if you
want different text on the release page.

### How scanning works

- A folder counts as a project when it has `.git`, `package.json`, `Cargo.toml`,
  `go.mod`, `package.blood`, `pyproject.toml`, `requirements.txt`, `setup.py`,
  `Package.swift`, `*.xcodeproj`, `deno.json` or `bun.lockb`.
- These folders are never searched: `node_modules`, `.git`, `target`, `build`,
  `dist`, `.next`, `.venv`, `venv`, `Pods`, `DerivedData`.
- It stops at 500 projects, and counts folders it cannot read as skipped.
- "Last worked on" is your latest commit or unsaved edit, or else the newest
  file.

### Files

| File | What it holds |
|---|---|
| `main.blood` | starts the app and runs the window |
| `app.blood` | the app's state and what each action does |
| `draw.blood`, `art.blood` | how the screens look |
| `scan.blood` | finds projects and their commands |
| `store.blood` | saves and loads your data |
| `git.blood`, `repo.blood`, `commits.blood` | everything read from Git |
| `activity.blood` | when you last worked on each project |
| `history.blood` | what changed lately, shown on the Activity page |
| `worker.blood`, `cache.blood` | reading Git in the background and remembering it |
| `actions.blood`, `launch.blood` | Finder, Terminal, editors and running commands |
| `fonts.blood`, `insights.blood`, `screen.blood`, `model.blood` | smaller helpers |
| `*_tests.blood` | tests |

The app uses the Geist fonts in `fonts/`, under the SIL Open Font License (see
`fonts/OFL.txt`).

## Licence

[MIT](LICENSE). You can use, change and share the code as long as you keep the
copyright notice. The fonts have their own licence, above.
