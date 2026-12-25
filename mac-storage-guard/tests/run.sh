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

# --- clean ---
new_home
put .npm/_cacache/sub/a 1
put .npm/_cacache/.hidden 1
run clean.sh npm-cache
check "cleans a safe id" test "$CODE" -eq 0
check "safe folder is emptied, hidden files too" test -z "$(ls -A "$FAKE/.npm/_cacache")"
check "safe folder itself remains" test -d "$FAKE/.npm/_cacache"

new_home
put .ollama/models/m 1
run clean.sh ollama-models
check "check id needs the flag" test "$CODE" -eq 2
check "check files remain without flag" test -f "$FAKE/.ollama/models/m"
run clean.sh --include-check-first ollama-models
check "check id cleans with flag" test ! -e "$FAKE/.ollama/models/m"

new_home
put Downloads/keep 1
run clean.sh downloads
check "leave id is refused" test "$CODE" -eq 2
run clean.sh --include-check-first downloads
check "leave id is refused with flag" test "$CODE" -eq 2
check "leave files remain" test -f "$FAKE/Downloads/keep"

new_home
put .npm/_cacache/a 1
run clean.sh npm-cache npm-cahce
check "one unknown id is refused" test "$CODE" -eq 2
check "one unknown id deletes nothing" test -f "$FAKE/.npm/_cacache/a"
run clean.sh 'npm.*'
check "pattern is not an id" test "$CODE" -eq 2
run clean.sh
check "no id is refused" test "$CODE" -eq 2
run clean.sh --include-check-first
check "flag without id is refused" test "$CODE" -eq 2

new_home
put Documents/precious 1
mkdir -p "$FAKE/.npm"; ln -s "$FAKE/Documents" "$FAKE/.npm/_cacache"
run clean.sh npm-cache
check "symlinked target is refused" test "$CODE" -eq 2
check "files behind target link remain" test -f "$FAKE/Documents/precious"

new_home
put Documents/_cacache/precious 1
ln -s "$FAKE/Documents" "$FAKE/.npm"
run clean.sh npm-cache
check "symlinked parent is refused" test "$CODE" -eq 2
check "files behind parent link remain" test -f "$FAKE/Documents/_cacache/precious"

new_home
put Documents/precious 1
mkdir -p "$FAKE/.npm/_cacache"; ln -s "$FAKE/Documents" "$FAKE/.npm/_cacache/link"
run clean.sh npm-cache
check "symlink inside cache is removed" test ! -e "$FAKE/.npm/_cacache/link"
check "its destination stays" test -f "$FAKE/Documents/precious"

OUT="$(HOME="/" /bin/bash "$ROOT/scripts/clean.sh" npm-cache 2>&1)"; CODE=$?
check "clean refuses HOME of /" test "$CODE" -eq 2

# --- low space warning (limit is 20 GB = 20971520 KB) ---
new_home
low() { OUT="$(HOME="$FAKE" STORAGE_GUARD_FREE_KB="$1" /bin/bash "$ROOT/scripts/low-space.sh" 2>&1)"; CODE=$?; }
low 19922944
check "warns at 19 GB" has "/storage-scan"
json_check() { if command -v node >/dev/null; then check "$@"; else echo "skip $1 (needs node)"; fi; }
json_check "warning is valid JSON" node -e 'JSON.parse(process.argv[1]).systemMessage.length' "$OUT"
low 22020096
check "silent at 21 GB" test -z "$OUT" -a "$CODE" -eq 0
low banana
check "silent on a non-number" test -z "$OUT" -a "$CODE" -eq 0
json_check "hooks.json is valid JSON" node -e 'require(process.argv[1]).hooks.SessionStart' "$ROOT/hooks/hooks.json"

# --- review fixes ---
new_home
put Library/Caches/x 1
put .ollama/models/m 1
put .cache/huggingface/hub/h 1
run scan.sh
check "app-caches note names what it covers" has "app-caches .*every app's cache, including the pip, Homebrew and Yarn rows"
check "ollama note warns about own models" has "ollama-models .*you made yourself are lost for good"
check "huggingface note says models" has "huggingface-models .*AI models you would have to download again"

new_home
put .npm/_cacache/a 1024
OUT="$(trap '' XFSZ; ulimit -f 0; HOME="$FAKE" BASH_COMPAT=50 /bin/bash "$ROOT/scripts/scan.sh" 2>&1)"
check "scan works on a full disk" has "npm-cache"
OUT="$(trap '' XFSZ; ulimit -f 0; HOME="$FAKE" BASH_COMPAT=50 /bin/bash "$ROOT/scripts/clean.sh" npm-cache 2>&1)"
check "clean works on a full disk" test ! -e "$FAKE/.npm/_cacache/a"

new_home
put .npm/_cacache/a 1
put Downloads/big 2048
mkdir "$TMP/partial"
printf '#!/bin/sh\ncase "$2" in *_cacache) printf "12345678\\t%%s\\n" "$2"; exit 1;; esac\nexec /usr/bin/du "$@"\n' > "$TMP/partial/du"
chmod +x "$TMP/partial/du"
OUT="$(HOME="$FAKE" PATH="$TMP/partial:$PATH" /bin/bash "$ROOT/scripts/scan.sh" 2>&1)"
check "partly blocked folder shows a minimum size" has "at least 11.8 GB .*npm-cache"
check "partly blocked folder is still sorted by size" test "$(line_of npm-cache)" -lt "$(line_of "your own files")"

check "clean command warns deletion is permanent" grep -qi "permanent" "$ROOT/commands/storage-clean.md"

# --- pull request review ---
new_home
put .cache/huggingface/hub/m 1
put .cache/huggingface/token 1
run clean.sh --include-check-first huggingface-models
check "hugging face models are removed" test ! -e "$FAKE/.cache/huggingface/hub/m"
check "hugging face login is kept" test -f "$FAKE/.cache/huggingface/token"

for alias in "/." "//"; do
  OUT="$(HOME="$alias" /bin/bash "$ROOT/scripts/scan.sh" 2>&1)"; CODE=$?
  check "HOME of $alias is refused" test "$CODE" -eq 2
done

# A parent turns into a shortcut after the check: the fake awk swaps it on its second run.
new_home
put .npm/_cacache/a 1
put Documents/_cacache/precious 1
mkdir "$TMP/swap"
cat > "$TMP/swap/awk" <<SWAP
#!/bin/sh
echo x >> "$TMP/swap/count"
if [ "\$(wc -l < "$TMP/swap/count")" -eq 2 ]; then
  mv "$FAKE/.npm" "$FAKE/.npm-real" && ln -s "$FAKE/Documents" "$FAKE/.npm"
fi
exec /usr/bin/awk "\$@"
SWAP
chmod +x "$TMP/swap/awk"
HOME="$FAKE" PATH="$TMP/swap:$PATH" /bin/bash "$ROOT/scripts/clean.sh" npm-cache >/dev/null 2>&1
check "link swapped in mid-clean keeps files" test -f "$FAKE/Documents/_cacache/precious"

check "warning also runs on resumed sessions" grep -q '"matcher": "startup|resume"' "$ROOT/hooks/hooks.json"

exit $FAILED
