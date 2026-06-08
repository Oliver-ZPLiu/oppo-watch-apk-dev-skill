# scrcpy Screen Mirroring

## Check Installation

```bash
scrcpy --version
```

If not found, user needs to install scrcpy:
- Windows: `scoop install scrcpy` or download from GitHub releases
- Ensure `adb` is in PATH

## Basic Mirror

```bash
scrcpy -s <DEVICE> --max-size 800 --stay-awake
```

- `--max-size 800` limits resolution for wearable screens
- `--stay-awake` prevents watch from sleeping during debug

## Fallback Options

If default settings fail:

```bash
# Force h264 codec
scrcpy -s <DEVICE> --max-size 600 --video-codec=h264 --stay-awake

# Reduce quality
scrcpy -s <DEVICE> --max-size 480 --video-codec=h264 --stay-awake --video-bit-rate=2M

# Windowed mode (not fullscreen)
scrcpy -s <DEVICE> --max-size 800 --stay-awake --window-title "OPPO Watch"
```

## OPPO Watch Specific Notes

- If scrcpy opens but shows a black screen or watch face, the target app may
  not be in the foreground. Launch it first:
  ```bash
  adb -s <DEVICE> shell am start -n <PACKAGE>/<ACTIVITY>
  ```
- If watch is on the charging screen or lock screen, user needs to dismiss
  it manually before scrcpy can mirror.
- OPPO Watch may use a non-standard display resolution. Check with:
  ```bash
  adb -s <DEVICE> shell wm size
  ```

## Common Failures

| Symptom | Likely Cause | Fix |
|---|---|---|
| `device unauthorized` | Watch not authorized | Tap "Allow" on watch |
| `no device` | USB disconnected | Re-plug cable |
| Encoder error | Device encoder not supported | Try `--video-codec=h264` |
| Window doesn't appear | scrcpy server crash | Update scrcpy, check adb version |
| Black screen | App not in foreground | `am start` the target activity |
| Shows charging page | Watch on charger screen | User swipes away manually |
| Laggy / choppy | High resolution | Reduce `--max-size` or `--video-bit-rate` |

## Important

scrcpy display issues are NOT app crashes. If the user says "app crashed" but
scrcpy just shows a black screen or home screen, verify with logcat before
concluding it is a crash.
