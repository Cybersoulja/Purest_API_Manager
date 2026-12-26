---
description: Suggest folders to hide from Spotlight search (changes nothing)
---

1. Ask which folder holds the user's code projects.
2. Inside that folder only, find large developer folders without changing anything:

   ```bash
   find "<that folder>" -type d \( -name node_modules -o -name .venv -o -name build -o -name dist \) -prune -exec du -sk {} + 2>/dev/null | sort -rn | head -20
   ```

3. Suggest which to hide from search. Say plainly that this frees very little
   space: it only stops Spotlight indexing them.
4. Walk them through it, one step at a time: System Settings > Spotlight >
   Search Privacy, then add the folder.

Never turn Spotlight off, and never change system settings yourself.
