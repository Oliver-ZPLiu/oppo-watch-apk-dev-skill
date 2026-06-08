# ADB Workflows

## Device States

| State | Meaning | Action |
|---|---|---|
| `device` | Connected and authorized | Proceed normally |
| `unauthorized` | Connected but not authorized | Ask user to tap "Allow" on watch screen |
| `offline` | Was connected, now lost | Re-plug USB, `adb kill-server && adb start-server` |
| `no devices` | Nothing detected | Check USB cable, try different port, verify adb drivers |

## Specify Device

Always use `-s <DEVICE>` when multiple devices may be connected:

```bash
adb -s <DEVICE> <command>
```

Get device serial:
```bash
adb devices
```

## Get Device ABI

Critical for native library compatibility:

```bash
adb -s <DEVICE> shell getprop ro.product.cpu.abilist
```

Typical OPPO Watch output: `arm64-v8a,armeabi-v7a,armeabi`

## Install APK

```bash
# Preserve data (preferred)
adb -s <DEVICE> install -r path\to\app.apk

# If install fails, check:
adb -s <DEVICE> shell pm list packages | Select-String "<package>"
```

Common install errors:
- `INSTALL_FAILED_INSUFFICIENT_STORAGE` → check device storage
- `INSTALL_FAILED_UPDATE_INCOMPATIBLE` → signature mismatch (need uninstall first — ask user)
- `INSTALL_FAILED_OLDER_SDK` → minSdkVersion too high for device

## Launch Activity

```bash
adb -s <DEVICE> shell am start -n <PACKAGE>/<ACTIVITY>
```

Force stop first if needed:
```bash
adb -s <DEVICE> shell am force-stop <PACKAGE>
```

## Check Installed Package

```bash
adb -s <DEVICE> shell dumpsys package <PACKAGE>
```

Useful grep targets:
```
versionCode
versionName
granted=true
targetSdk
```

## Check Running Process

```bash
adb -s <DEVICE> shell pidof <PACKAGE>
```

If empty → app is not running.

## Screenshot

```bash
adb -s <DEVICE> exec-out screencap -p > screen.png
```

## Shell Access

```bash
adb -s <DEVICE> shell
```

## Restart ADB Server

```bash
adb kill-server
adb start-server
```

---

## Prohibited Commands

Do NOT run these without explicit user request:

- `adb uninstall`
- `adb shell pm clear`
- `fastboot`
- `adb reboot`
- `adb shell rm -rf /data/...`
- Any factory reset or wipe command
