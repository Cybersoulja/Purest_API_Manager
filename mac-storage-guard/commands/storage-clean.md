---
description: Free up storage, removing only what you approve
---

1. Run `"${CLAUDE_PLUGIN_ROOT}/scripts/scan.sh"` and show the table.
2. List each `safe` item with its size. Ask which to remove, then **stop and wait** for an answer.
3. Ask about each `check first` item separately, saying what would be lost. `app-caches`
   covers every app's cache.
4. Ask the user to quit the related apps before cleaning.
5. Run `"${CLAUDE_PLUGIN_ROOT}/scripts/clean.sh" <approved ids>`. Add
   `--include-check-first` as the first argument only when the user approved a
   `check first` item.
6. Run the scan again and say how much space came back.

Never delete `leave alone` items, and never delete files any other way (no `rm`),
even if `clean.sh` refuses. Explain the refusal instead. A yes to one item is not
a yes to another.
