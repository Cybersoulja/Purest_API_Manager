#!/bin/bash
# Tests for Mac Storage Guard. Every test uses a throwaway fake home folder.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=0

check() { # name, command...
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok   $name"; else echo "FAIL $name"; FAILED=1; fi
}
new_home() { FAKE="$(mktemp -d "$TMP/fake home.XXXXXX")"; }
put() { # path under the fake home, size in KB
  mkdir -p "$FAKE/$(dirname "$1")"
  dd if=/dev/urandom of="$FAKE/$1" bs=1024 count="$2" 2>/dev/null
}
run() { # script, args... -> sets OUT and CODE
  local script="$1"; shift
  OUT="$(HOME="$FAKE" /bin/bash "$ROOT/scripts/$script" "$@" 2>&1)"; CODE=$?
}
line_of() { printf '%s\n' "$OUT" | grep -n "$1" | head -1 | cut -d: -f1; }
has() { printf '%s\n' "$OUT" | grep -q -- "$1"; }

# --- scan ---
new_home
put .npm/_cacache/a 1024
put .ollama/models/b 2048
run scan.sh
check "scan lists biggest first" test "$(line_of ollama-models)" -lt "$(line_of npm-cache)"
check "scan labels check first" has "check first.*ollama-models"
check "scan labels safe" has "safe.*npm-cache"
check "scan skips missing folders" test -z "$(line_of brew-cache)"

new_home
put .npm/_cacache/a 1
mkdir "$TMP/bin"; printf '#!/bin/sh\nexit 1\n' > "$TMP/bin/du"; chmod +x "$TMP/bin/du"
OUT="$(HOME="$FAKE" PATH="$TMP/bin:$PATH" /bin/bash "$ROOT/scripts/scan.sh" 2>&1)"
check "unreadable folder shows unknown" has "unknown.*npm-cache"

OUT="$(HOME="" /bin/bash "$ROOT/scripts/scan.sh" 2>&1)"; CODE=$?
check "empty HOME is refused" test "$CODE" -eq 2
OUT="$(HOME="/" /bin/bash "$ROOT/scripts/scan.sh" 2>&1)"; CODE=$?
check "HOME of / is refused" test "$CODE" -eq 2

new_home
put .npm/_cacache/a 1
put Downloads/keep 1
before="$(find "$FAKE" | sort)"
run scan.sh
check "scan succeeds" test "$CODE" -eq 0
check "scan deletes nothing" test "$before" = "$(find "$FAKE" | sort)"

exit $FAILED
