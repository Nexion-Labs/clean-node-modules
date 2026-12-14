#!/usr/bin/env bash
# clean-node-modules.sh (fast)
# Usage: ./clean-node-modules.sh [root_dir] [days] [--delete]

ROOT="${1:-$HOME/Projects}"
DAYS="${2:-60}"
MODE="${3:-}"
JOBS="$(sysctl -n hw.ncpu)"
export CUTOFF=$(( $(date +%s) - DAYS*86400 ))
export MODE

worker() {
  nm="$1"; proj="${nm%/node_modules}"
  [ -f "$proj/package.json" ] || exit 0

  # Check mtime with stat: no extra find process per project
  for f in "$proj"/package.json "$proj"/*lock*; do
    [ -e "$f" ] || continue
    [ "$(stat -f %m "$f")" -gt "$CUTOFF" ] && exit 0   # active project, skip
  done

  size_kb=$(du -sk "$nm" 2>/dev/null | cut -f1)
  echo "$size_kb $nm"
  [ "$MODE" = "--delete" ] && rm -rf "$nm"
}
export -f worker

# One find pass: prune heavy/irrelevant dirs, stop at first node_modules
find "$ROOT" \
  \( -name .git -o -name Library -o -name .Trash -o -name .cache \) -prune -o \
  -name node_modules -type d -prune -print0 2>/dev/null |
  xargs -0 -n1 -P "$JOBS" bash -c 'worker "$0"' |
  sort -rn |
  awk '{ s=$1; $1=""; t+=s; printf "%8.1f MB %s\n", s/1024, $0 }
       END { printf "\nTotal: %.2f GB\n", t/1024/1024 }'

[ "$MODE" != "--delete" ] && echo "(Dry-run. Add --delete to remove for real.)"