# Mac Storage Guard: design (approved)

## Intent
A Claude Code plugin that helps get back, and keep, free space on a 13-inch MacBook Pro
without losing anything important.

## Goals
- `/storage-scan`: show what uses space, biggest first. Deletes nothing.
- `/storage-clean`: list what is safe to remove and wait for a yes.
- `/spotlight-help`: suggest folders to hide from search and walk through System Settings.
- Warn at the start of a Claude Code session when free space is low.

## Non-goals
- Automatic or scheduled deletion.
- Turning Spotlight off.

## Anti-goals
- Touching documents, photos or projects without being asked.
- Claiming that hiding folders from Spotlight frees much space.

## Constraints
- Lives in `mac-storage-guard/` in this repository; separate from the React app.
- Works on the latest macOS (Apple chip) and on macOS 26 (Intel).
- Every item is labelled **safe** (rebuilds itself), **check first** (costly to get back,
  such as downloaded AI models) or **leave alone**.
- Spotlight folders are added by hand in System Settings; the plugin only guides.

## Approaches
1. **Report first, clean on approval (chosen).** Safest; the user sees what goes. Needs a yes each time.
2. **Automatic cleanup on a schedule.** Hands-off, but can delete something wanted and needs
   a background job outside Claude Code.

The user picked 1.

## Left to the builder
Scan locations, script language, the low-space threshold and output layout.
