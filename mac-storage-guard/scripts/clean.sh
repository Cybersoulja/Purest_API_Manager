#!/bin/bash
# Empties catalog folders by id. Usage: clean.sh [--include-check-first] id...
# Exit 0 done, 1 some files could not be removed, 2 refused (nothing deleted).
. "$(dirname "$0")/catalog.sh"
require_home

refuse() { echo "Refused, nothing was deleted: $1" >&2; exit 2; }

include_check=no
if [ "$1" = "--include-check-first" ]; then include_check=yes; shift; fi
[ $# -gt 0 ] || refuse "no id was given."

# Sets found, label and path for an id (no here-strings: they need a temp file).
entry() {
  local line rest
  line="$(catalog | awk -F'|' -v id="$1" '$1 == id')"
  found="${line%%|*}"; rest="${line#*|}"
  label="${rest%%|*}"; rest="${rest#*|}"
  path="${rest%%|*}"
}
real_home="$(cd "$HOME" && pwd -P)"

# Check every id before deleting anything.
for id in "$@"; do
  entry "$id"
  [ -n "$found" ] || refuse "'$id' is not in the list."
  [ "$label" != leave ] || refuse "'$id' is marked leave alone."
  [ "$label" != check ] || [ "$include_check" = yes ] || refuse "'$id' is marked check first."
  if [ -e "$HOME/$path" ] || [ -L "$HOME/$path" ]; then
    real="$(cd "$HOME/$path" 2>/dev/null && pwd -P)"
    [ "$real" = "$real_home/$path" ] || refuse "'$id' is a shortcut (symlink) or cannot be opened."
  fi
done

status=0
for id in "$@"; do
  entry "$id"
  if [ ! -d "$HOME/$path" ]; then
    echo "$id: nothing to clean."
  elif find "$real_home/$path" -mindepth 1 -delete 2>/dev/null; then
    echo "$id: cleaned."
  else
    echo "$id: cleaned, but some files could not be removed."
    status=1
  fi
done
exit $status
