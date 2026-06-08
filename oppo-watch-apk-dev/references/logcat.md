# Logcat Crash Triage

## Standard Log Capture Workflow

```bash
# 1. Clear old logs
adb -s <DEVICE> logcat -c

# 2. Reproduce the issue

# 3. Dump logs
adb -s <DEVICE> logcat -d -v time > crash-log.txt
```

## Filter by Tag

```bash
adb -s <DEVICE> logcat -d -v time *:E
```

Or pipe through Select-String / grep for specific tags.

## Key Search Terms

### Java Crash

```
AndroidRuntime
FATAL EXCEPTION
java.lang.RuntimeException
```

### Native Crash

```
DEBUG
signal
backtrace
UnsatisfiedLinkError
```

### Class Loading

```
NoClassDefFoundError
ClassNotFoundException
```

### Permission

```
SecurityException
Permission Denial
```

### Network

```
NetworkOnMainThreadException
SSLHandshakeException
SocketTimeoutException
ConnectException
```

### ANR

```
ANR in
Input dispatching timed out
```

## Diagnosis Steps

1. **Identify the exception type** — Java crash, native crash, or ANR.
2. **Find the first frame** in the stack trace that is from YOUR package
   (not system/framework code).
3. **Note the line number** and source file.
4. **Check root cause**: null pointer, missing permission, ABI mismatch,
   network on main thread, etc.
5. **Propose minimal fix**.

## Report Format

```
## Symptom
What the user observed.

## Key Stack / Log Lines
(relevant excerpts)

## Root Cause
Analysis of the failure.

## Minimal Fix
Specific code or config change.

## Validation
How to confirm the fix works.
```

## Tips for OPPO Watch

- Watch logcat can be noisy. Filter aggressively by package name.
- Wearable apps often hit `SecurityException` for runtime permissions
  that are not auto-granted on Wear OS / proprietary watch OS.
- If `UnsatisfiedLinkError` appears, check ABI compatibility
  (see `references/packaging.md`).
