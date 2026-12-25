#!/bin/bash
# Shows what uses space, biggest first. Deletes nothing.
. "$(dirname "$0")/catalog.sh"
require_home

catalog | while IFS='|' read -r id label path note; do
  dir="$HOME/$path"
  [ -d "$dir" ] || continue
  if out="$(du -sk "$dir" 2>/dev/null)"; then
    kb="${out%%[!0-9]*}"
  else
    kb=-1
  fi
  [ "$label" = check ] && label="check first"
  [ "$label" = leave ] && label="leave alone"
  printf '%s|%s|%s|%s\n' "$kb" "$label" "$id" "$note"
done | sort -t'|' -k1,1nr | awk -F'|' '
  BEGIN { printf "%-9s  %-11s  %-18s  %s\n", "SIZE", "LABEL", "ID", "NOTE" }
  {
    if ($1 < 0)             size = "unknown"
    else if ($1 >= 1048576) size = sprintf("%.1f GB", $1 / 1048576)
    else if ($1 >= 1024)    size = sprintf("%.1f MB", $1 / 1024)
    else                    size = sprintf("%d KB", $1)
    printf "%-9s  %-11s  %-18s  %s\n", size, $2, $3, $4
  }'
