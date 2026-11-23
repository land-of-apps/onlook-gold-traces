#!/usr/bin/env bash
# Rebuilds the appmap-base and appmap-head branches for this case in ./repo and runs
# the gold trace comparison. With RECORD=1 it also installs, re-records and blesses.
# With PREPARE_DB=1 it first applies the project's migrations to the database named
# by SUPABASE_DATABASE_URL, with stand-ins for what Supabase provides (setup-db.sh).
set -euo pipefail
cd "$(dirname "$0")"

UPSTREAM="https://github.com/onlook-dev/onlook"
BASE="cb97e012729eca441e09b1503282cb4bc2f4bcfb"
HEAD="57ce1ccfacc7e8484cae59013a2b1e34518560e5"
GOLD_DIR="apps/web/client/gold_traces"          # relative to the repository root

SKILLS="${SKILLS:-$PWD/../../skills}"
if [ ! -d "$SKILLS/appmap-review" ]; then
  git clone --depth 1 https://github.com/getappmap/skills "$SKILLS"
fi
APPMAP="${APPMAP:-$HOME/.appmap/bin/appmap}"
if ! command -v "$APPMAP" >/dev/null 2>&1 && ! command -v appmap >/dev/null 2>&1; then
  echo "AppMap CLI not found. Install the AppMap IDE extension (it installs ~/.appmap/bin/appmap)" >&2
  echo "or put 'appmap' on PATH, then run again." >&2
  exit 1
fi

if [ ! -d repo/.git ]; then
  git clone --filter=blob:none "$UPSTREAM" repo
fi
cd repo

apply() {  # branch  upstream-sha  files-subdir
  git checkout -q -B "$1" "$2"
  cp -R "../files/$3/." .
  git add -A
  git -c user.name=goldtrace -c user.email=goldtrace@example.invalid commit -q -m "appmap: recording config and gold traces on $3"
}
apply appmap-base "$BASE" base
apply appmap-head "$HEAD" head

# The database the tests run against. A plain PostgreSQL 16 stood in for Supabase
# when this case was made. The README says what that stand-in could not show.
export SUPABASE_DATABASE_URL="${SUPABASE_DATABASE_URL:-postgresql://postgres@127.0.0.1:54330/onlook_test}"

if [ "${PREPARE_DB:-0}" = "1" ]; then
  # Needs psql on PATH. Homebrew puts it under "$(brew --prefix postgresql@16)/bin".
  ../setup-db.sh "$PWD" "$SUPABASE_DATABASE_URL"
fi

if [ "${RECORD:-0}" = "1" ]; then
  for b in appmap-base appmap-head; do
    git checkout -q "$b"
    bun install --frozen-lockfile
    node "$SKILLS/appmap-gold-traces/assets/manage.mjs" check  --dir "$GOLD_DIR" --record
    node "$SKILLS/appmap-gold-traces/assets/manage.mjs" update --dir "$GOLD_DIR"
    git add -A
    git -c user.name=goldtrace -c user.email=goldtrace@example.invalid commit -q -m "appmap: re-recorded gold traces on $b" || true
  done
fi

git checkout -q appmap-head
node "$SKILLS/appmap-review/assets/review.mjs" compare --base appmap-base --head appmap-head --dir "$GOLD_DIR"
echo
echo "Interpret the compare output with skills/appmap-review/SKILL.md. The review that was written from it is ../REVIEW.md."
