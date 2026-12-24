# Force Crash and Recovery

**Last resort on macOS. This can lose unsaved work.** Try saving normally first. Sending SIGSEGV deliberately crashes the process and may trigger recovery. Saving is never guaranteed. Replace `<PID>` with the verified After Effects process ID in Terminal.

```bash
kill -SEGV <PID>
```
