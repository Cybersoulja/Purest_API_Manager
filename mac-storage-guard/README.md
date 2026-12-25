# Mac Storage Guard

A Claude Code plugin that shows what fills your Mac's storage and cleans only what you approve.

## Start it

In Terminal, from the folder that contains `mac-storage-guard`:

```bash
claude --plugin-dir ./mac-storage-guard
```

(`--plugin-dir` loads the plugin for that session only.)

## Use it

| Type this | What happens |
|---|---|
| `/storage-scan` | Shows what uses space. Deletes nothing. |
| `/storage-clean` | Removes only what you say yes to. |
| `/spotlight-help` | Helps you hide developer folders from search. |

When you start or resume a session with less than 20 GB free, you get a warning.

**Deleted files are gone for good.** They do not go to the Trash.

## Check it worked

Type `/storage-scan`. You should see a table with SIZE, LABEL, ID and NOTE.

## Common problems

- **A size says `at least` or `unknown`:** macOS blocked all or part of the folder. Open System Settings >
  Privacy & Security > Full Disk Access, turn it on for your terminal app, then restart it.
- **The commands are missing:** check you started `claude` with `--plugin-dir`.
- **"some files could not be removed":** quit the app that uses them and try again.

## Test

```bash
bash mac-storage-guard/tests/run.sh
```
