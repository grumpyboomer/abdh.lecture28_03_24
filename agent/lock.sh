#!/usr/bin/env bash
# One agent at a time. State lives in agent/LOCK on this branch; a plain (never forced)
# push is the arbiter, so of two simultaneous runs exactly one wins.
#   lock.sh acquire <run-id>    exit 0 = go; 3 = another run is active; 4 = expired; 1 = error
#   lock.sh heartbeat <run-id>  also pushes any commits made so far; at least every 30 min
#   lock.sh release <run-id>
set -uo pipefail
BRANCH=claude/oss-agent-progress
EXPIRES=2027-01-02T04:00:00Z   # two hours before the weekly reset
STALE=5400                     # seconds without a heartbeat before a lock is taken over
cd "$(git rev-parse --show-toplevel)" || exit 1
cmd=${1:?command}; id=${2:?run id}; now=$(date -u +%s)
owner() { sed -n 's/^owner=//p' agent/LOCK 2>/dev/null; }
beat() { sed -n 's/^beat=//p' agent/LOCK 2>/dev/null; }
save() {
  for f in PROGRESS.md DASHBOARD.md; do
    [ "$(git cat-file -s "HEAD:$f" 2>/dev/null || echo 0)" -gt 500 ] || { echo "$f is nearly empty in HEAD: restore it first"; return 1; }
  done
  printf 'owner=%s\nbeat=%s\n' "$1" "$now" > agent/LOCK
  git add agent/LOCK && git commit -q -m "$2" -- agent/LOCK && git push -q origin "HEAD:refs/heads/$BRANCH"
}
case $cmd in
  acquire)
    [ "$now" -lt "$(date -u -d "$EXPIRES" +%s)" ] || { echo "EXPIRED: stop, do no work"; exit 4; }
    [ -z "$(git status --porcelain)" ] || { echo "working tree not clean"; exit 1; }
    git fetch -q origin "$BRANCH" && git checkout -q -B "$BRANCH" FETCH_HEAD || exit 1
    o=$(owner); b=$(beat)
    if [ -n "$o" ] && [ "$o" != "$id" ] && [ $((now - ${b:-0})) -lt $STALE ]; then
      echo "BUSY: $o, last heartbeat $((now - b))s ago"; exit 3
    fi
    save "$id" "lock: acquire $id" || { git reset -q --hard FETCH_HEAD; echo "BUSY: lost the race"; exit 3; }
    echo "ACQUIRED $id" ;;
  heartbeat|release)
    [ "$(owner)" = "$id" ] || { echo "lock is not ours: $(owner)"; exit 3; }
    if [ "$cmd" = release ]; then save "" "lock: release $id"; else save "$id" "lock: heartbeat $id"; fi ||
      { echo "push failed: another run took over, or no network"; exit 3; }
    echo "$cmd ok" ;;
  *) echo "unknown command"; exit 1 ;;
esac
