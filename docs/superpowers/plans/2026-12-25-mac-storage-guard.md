# Mac Storage Guard Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Claude Code plugin that shows what fills a Mac's storage and cleans only what the user approves.

**Architecture:** Three slash commands call small shell scripts that share one fixed list of locations (the catalog). The scripts can only delete what is in the catalog. A session-start hook warns when space is low.

**Tech Stack:** `/bin/bash` 3.2 (ships with macOS, nothing to install), Claude Code plugin files.

**Spec:** `docs/superpowers/specs/2026-12-25-mac-storage-guard-design.md`

## Global Constraints

- Everything lives in `mac-storage-guard/`; the React app is not touched.
- Works on the latest macOS (Apple chip) and macOS 26 (Intel): no `declare -A`, `mapfile`, GNU-only flags, or Python/Node.
- Labels are exactly `safe`, `check first`, `leave alone` (catalog values `safe`, `check`, `leave`).
- No automatic or scheduled deletion; Spotlight is never turned off.
- Tests run against a temporary fake `HOME`, never the real one.

## Review Focus

- A catalog folder (or a parent of it) is a symlink, e.g. into Documents: nothing is deleted.
- `HOME` is empty or `/`: scripts stop with an error.
- A home path with spaces: scan and clean still work.
- macOS blocks reading a folder: its size shows `unknown`, not `0`.
- An unknown or misspelled id, mixed with valid ones: nothing at all is deleted.

---

### Task 1: Scan

**Files:**
- Create: `mac-storage-guard/.claude-plugin/plugin.json`, `scripts/catalog.sh`, `scripts/scan.sh`, `commands/storage-scan.md`, `tests/run.sh` (all under `mac-storage-guard/`)

**Interfaces:**
- Produces: `catalog` (function, prints `id|label|relative/path|note` lines); `require_home` (exit 2 if `HOME` is empty, not a directory, or resolves to `/`); `scan.sh` prints `SIZE  LABEL  id  note`, biggest first.

Catalog:

| id | label | path under HOME |
|---|---|---|
| `npm-cache` | safe | `.npm/_cacache` |
| `pip-cache` | safe | `Library/Caches/pip` |
| `brew-cache` | safe | `Library/Caches/Homebrew` |
| `yarn-cache` | safe | `Library/Caches/Yarn` |
| `xcode-build` | safe | `Library/Developer/Xcode/DerivedData` |
| `app-caches` | check | `Library/Caches` |
| `ollama-models` | check | `.ollama/models` |
| `huggingface-models` | check | `.cache/huggingface/hub` |
| `ios-backups` | leave | `Library/Application Support/MobileSync/Backup` |
| `claude-history` | leave | `.claude/projects` |
| `downloads` | leave | `Downloads` |

- [ ] **Step 1: Write failing tests** in `tests/run.sh` (small `check "name" condition` helper, exit 1 on any failure), using a fake `HOME` with a space in its path:
  - `scan lists biggest first`: a 2 MB `ollama-models` appears above a 1 MB `npm-cache`, labelled `check first` and `safe`.
  - `scan skips missing folders`: `brew-cache` absent from output.
  - `unreadable folder shows unknown` (skip when run as root).
  - `empty HOME is refused`: exit code 2.
  - `scan deletes nothing`: file list before equals file list after.
- [ ] **Step 2:** Run `bash mac-storage-guard/tests/run.sh`. Expected: FAIL (scripts missing).
- [ ] **Step 3:** Implement `catalog.sh` and `scan.sh` (`du -sk` for sizes; if `du` fails, print `at least` its partial total, or `unknown` when there is none). Note for `app-caches`: "every app's cache, including the pip, Homebrew and Yarn rows".
- [ ] **Step 4:** Add `plugin.json` (`name`: `mac-storage-guard`, `version`: `0.1.0`, `description`) and `storage-scan.md`, which runs `"${CLAUDE_PLUGIN_ROOT}/scripts/scan.sh"`, explains the three labels in plain words, and deletes nothing.
- [ ] **Step 5:** Run the tests. Expected: PASS. Commit `feat: add storage scan`.

### Task 2: Clean

**Files:**
- Create: `mac-storage-guard/scripts/clean.sh`, `mac-storage-guard/commands/storage-clean.md`
- Modify: `mac-storage-guard/tests/run.sh`

**Interfaces:**
- Consumes: `catalog`, `require_home` from Task 1.
- Produces: `clean.sh [--include-check-first] id...`; exit 0 on success, 2 on refusal. It empties the folder and keeps the folder itself.

- [ ] **Step 1: Write failing tests:**
  - `cleans a safe id` (hidden files too; folder remains).
  - `check id needs the flag`: exit 2, file remains.
  - `leave id is always refused`, with and without the flag.
  - `one unknown id deletes nothing`.
  - `no id deletes nothing`: exit 2.
  - `symlinked target or parent is refused`: files behind the link remain.
  - `symlink inside a cache`: the link goes, its destination stays.
- [ ] **Step 2:** Run tests. Expected: new ones FAIL.
- [ ] **Step 3:** Implement: validate every id before deleting any; compare `cd "$dir" && pwd -P` with the physical `HOME` plus the catalog path; to delete, step into the folder, compare again, then `find . -mindepth 1 -delete`.
- [ ] **Step 4:** Write `storage-clean.md`: run the scan, list what would go and its size, wait for the user's yes, ask separately for each `check first` item, tell them to quit the related app first, then run `clean.sh` with only the approved ids.
- [ ] **Step 5:** Run tests. Expected: PASS. Commit `feat: add approved cleanup`.

### Task 3: Warning, Spotlight help, README

**Files:**
- Create: `mac-storage-guard/scripts/low-space.sh`, `hooks/hooks.json`, `commands/spotlight-help.md`, `README.md` (all under `mac-storage-guard/`)
- Modify: `mac-storage-guard/tests/run.sh`

**Interfaces:**
- Produces: `low-space.sh` prints `{"systemMessage":"..."}` when free space is under 20 GB, otherwise nothing; always exit 0. `STORAGE_GUARD_FREE_KB` overrides the measured value for tests.

- [ ] **Step 1: Write failing tests:** `warns at 19 GB` (valid JSON naming `/storage-scan`), `silent at 21 GB`, `silent and exit 0 on a non-number`.
- [ ] **Step 2:** Run tests. Expected: new ones FAIL.
- [ ] **Step 3:** Implement `low-space.sh` (`df -Pk "$HOME"`) and `hooks.json` (`SessionStart`, matcher `startup|resume`).
- [ ] **Step 4:** Write `spotlight-help.md`: find large developer folders (`node_modules`, `.venv`, `build`, `dist`) without changing anything; guide the user through System Settings > Spotlight > Search Privacy; say this frees little space.
- [ ] **Step 5:** Write `README.md`: what it does, how to start it (`claude --plugin-dir ./mac-storage-guard`), how to check it worked, common errors (Full Disk Access shows `unknown`).
- [ ] **Step 6:** Run tests (PASS) and, if the `claude` command is available, `claude plugin validate mac-storage-guard` (passes). Commit `feat: add low-space warning and Spotlight help`.
