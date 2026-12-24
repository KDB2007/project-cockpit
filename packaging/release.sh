#!/bin/sh
# Check, build and publish a new version on GitHub.
# First set the new version in package.blood and update.blood, commit and push.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "Not released: $1" >&2; exit 1; }

BLOOD=${BLOOD:-$(command -v blood || echo "$HOME/.blood/bin/blood")}
REPO=KDB2007/project-cockpit
VERSION=$(sed -n 's/^ *version: "\(.*\)"/\1/p' package.blood)
APP_VERSION=$(sed -n 's/^pub const APP_VERSION: str = "\(.*\)"/\1/p' update.blood)

[ "$VERSION" = "$APP_VERSION" ] || fail "package.blood says $VERSION but update.blood says $APP_VERSION."
command -v gh >/dev/null || fail "the GitHub command line tool (gh) is not installed."
[ "$(git branch --show-current)" = main ] || fail "switch to the main branch first."
[ -z "$(git status --porcelain)" ] || fail "there are uncommitted changes."
git fetch -q origin main
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || fail "main is not the same as on GitHub. Pull or push first."
if gh release view "v$VERSION" -R "$REPO" >/dev/null 2>&1; then
    fail "v$VERSION is already published. Raise the version number."
fi

"$BLOOD" check
"$BLOOD" test
sh packaging/package.sh

printf 'Publish v%s for everyone to download? [y/N] ' "$VERSION"
read -r answer
[ "$answer" = y ] || fail "you did not answer y."

gh release create "v$VERSION" "dist/ProjectCockpit-$VERSION.dmg" -R "$REPO" \
    --target "$(git rev-parse HEAD)" --title "Project Cockpit $VERSION" \
    --notes-file packaging/release-notes.md
