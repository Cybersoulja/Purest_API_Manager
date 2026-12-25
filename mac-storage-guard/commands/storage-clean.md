---
description: Free up storage, removing only what you approve
---

Deleting is **permanent**: nothing goes to the Trash. Tell the user this before asking.

1. Run `"${CLAUDE_PLUGIN_ROOT}/scripts/scan.sh"` and show the table.
2. List each `safe` item with its size. Ask which to remove, then **stop and wait** for an answer.
3. Ask about each `check first` item separately, saying what would be lost, and **wait**
   for each answer. `app-caches` covers every app's cache, so approving it also removes
   the pip, Homebrew and Yarn caches, even if the user said no to those.
4. Ask the user to quit the related apps before cleaning.
5. Run `"${CLAUDE_PLUGIN_ROOT}/scripts/clean.sh" <approved ids>`. Add
   `--include-check-first` as the first argument only when the user approved a
   `check first` item.
6. Run the scan again and say how much space came back.

Never delete `leave alone` items, and never delete files any other way (no `rm`),
even if `clean.sh` refuses. Explain the refusal instead. A yes to one item is not
a yes to another.
