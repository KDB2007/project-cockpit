This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` after edits, and `blood test` once when the change is complete and before committing (both auto-sync disk).

## Keeping compute low

This project is built on an 8 GB Mac. A `blood test`, `blood build` or cold `blood check` peaks near 1 GB of memory.

- Run one `blood` command at a time, never from several agents at once.
- While editing, use `blood check` (about 1 s when warm, against about 10 s for `blood test`). Naming a test file does not save time: compiling is most of the cost.
- `blood build` is already a release build. Don't build and then run `packaging/package.sh`, which builds again; package only to install or release.
- Screenshots: shrink with `sips -Z 1200 shot.png` before reading one, and render only the pages that changed.
- Start a new agent session for each feature. A long session resends its whole history on every step.
- Use a subagent only when asked: it starts cold and reads the project again.
