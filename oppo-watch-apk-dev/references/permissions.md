# Permissions & Manifest

## Check Permissions in APK

```bash
aapt dump badging app.apk | Select-String "uses-permission"
```

Without `aapt`, inspect `AndroidManifest.xml` from the APK.

## Check Granted Permissions on Device

```bash
adb -s <DEVICE> shell dumpsys package <PACKAGE> | Select-String "granted=true"
```

## Runtime Permissions

Android 6.0+ requires runtime requests for dangerous permissions:

| Permission | Category | Use Case |
|---|---|---|
| `RECORD_AUDIO` | Dangerous | Mic recording, STT |
| `INTERNET` | Normal | Network access |
| `ACCESS_NETWORK_STATE` | Normal | Check connectivity |
| `BLUETOOTH` / `BLUETOOTH_CONNECT` | Dangerous | BT communication |
| `POST_NOTIFICATIONS` | Dangerous | Notifications (API 33+) |

- Normal permissions are granted automatically at install.
- Dangerous permissions must be requested at runtime.
- On wearable devices, some permissions may behave differently than on phones.

## Remove Unused Permissions

Reducing permissions:
- Decreases user approval friction.
- Reduces attack surface.
- Prevents confusion about what the app actually needs.

Audit the manifest and remove any permission not actively used in code.

## SecurityException Troubleshooting

1. Check logcat for `SecurityException` with the specific permission name.
2. Verify the permission is declared in `AndroidManifest.xml`.
3. Verify it is requested at runtime (for dangerous permissions).
4. Check if the user denied the permission (use `ActivityCompat.checkSelfPermission`).
5. On some watch OS variants, certain permissions may be permanently denied
   or unavailable.

## Common Wearable Permission Gotchas

- `RECORD_AUDIO` on watches may require additional manufacturer approval.
- `BODY_SENSORS` may be restricted on some wearable platforms.
- `ACCESS_FINE_LOCATION` is rarely needed for watch apps unless using GPS.
- `WAKE_LOCK` is a normal permission but should be used sparingly on watches
  to preserve battery.
