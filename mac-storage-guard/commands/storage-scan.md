---
description: Show what is using storage on this Mac (deletes nothing)
allowed-tools: Bash("${CLAUDE_PLUGIN_ROOT}/scripts/scan.sh")
---

Run this command and show the user its table:

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/scan.sh"
```

Then explain in plain words:

- **safe**: temporary files that rebuild themselves.
- **check first**: costly to get back, such as AI models.
- **leave alone**: never deleted by this plugin.

`at least` or `unknown` usually means macOS blocked reading that folder (Full Disk Access).
Do not delete anything. If the user wants space back, suggest `/storage-clean`.
