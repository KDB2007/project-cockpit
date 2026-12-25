# Verify recipe

- Check: `blood check`. Test: `blood test`. (`~/.blood/bin/blood` if `blood` is not on PATH.)
- Build: `blood build cockpit.main -o ./cockpit`.
- App bundle and DMG: `sh packaging/package.sh` (macOS; writes to `dist/`).
- Never run `packaging/release.sh`: it publishes a release.
- The app reads real folders. It must not change your repositories unless you press Pull, Fetch or Move to Bin, so don't press those while testing.
