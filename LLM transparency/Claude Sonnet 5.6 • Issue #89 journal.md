# Claude Sonnet 5.6 • Issue #89 journal

## 2026-12-28 · Say why the reentrancy code is necessary

- **Written by:** Claude Sonnet 5.6
- **Director:** Ky (@KyNorthstar on GitHub)
- **Agents used:** single agent
- **Verification:** `swiftc -parse` on the two changed Swift files, on Linux. The app was not built. The change is comments only.

### Problem

The review of PR #93 found that three comments did not tell the reader why the code is necessary: `NowPlayingStore.newestPlayRequestID`, the repeat mode check in `NowPlayingStore.load()`, and `PlayerControls.newestUserAction`. Commit `0a0be82` also removed `pendingUserActionCount`, thus the transport buttons are not disabled while an action runs.

### Chosen design

Each comment gives the purpose first. The comment of `newestPlayRequestID` gives the two steps for a new function that must use it. The comment of the repeat mode check gives the known limit of a value comparison.

### Open risks

The scrub example in the comment of `newestUserAction` follows from the design. It was not reproduced on a device.
