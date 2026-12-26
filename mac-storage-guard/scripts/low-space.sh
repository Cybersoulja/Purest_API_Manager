#!/bin/bash
# Warns when less than 20 GB is free. Always exits 0 so it never blocks a session.
limit_kb=20971520
free_kb="${STORAGE_GUARD_FREE_KB:-$(df -Pk "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')}"
case "$free_kb" in ''|*[!0-9]*) exit 0 ;; esac
if [ "$free_kb" -lt "$limit_kb" ]; then
  printf '{"systemMessage":"Low storage: about %s GB free. Type /storage-scan to see what is using space."}\n' $((free_kb / 1048576))
fi
exit 0
