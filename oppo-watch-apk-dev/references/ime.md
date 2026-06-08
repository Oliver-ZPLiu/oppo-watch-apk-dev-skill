# Input Method (IME) Debugging

## Key Concepts

- Android apps **cannot** force-open a specific IME's voice input UI directly.
- Apps can request the system to show the soft keyboard via
  `InputMethodManager.showSoftInput()`.
- If the system IME supports voice input, the voice result is回填 (filled back)
  into the `EditText`.
- **IME voice input** and **in-app microphone recording / STT** are two
  completely different approaches.

## Check Current IME

```bash
# Default input method
adb -s <DEVICE> shell settings get secure default_input_method

# List available IMEs
adb -s <DEVICE> shell ime list -s

# Full IME dump
adb -s <DEVICE> shell dumpsys input_method
```

## App-Side IME Integration

### Show Soft Keyboard

```kotlin
editText.requestFocus()
val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as InputMethodManager
imm.showSoftInput(editText, InputMethodManager.SHOW_IMPLICIT)
```

### IME Action

```kotlin
editText.imeOptions = EditorInfo.IME_ACTION_SEND
editText.setOnEditorActionListener { _, actionId, _ ->
    if (actionId == EditorInfo.IME_ACTION_SEND) {
        // handle send
        true
    } else false
}
```

## Voice Input via System IME

- The system IME (e.g., Gboard, OPPO stock keyboard) may have a microphone
  button.
- The recognized text is committed to the EditText automatically.
- The app does NOT receive raw audio — only the text result.
- This is suitable for text input, not for audio recording or custom STT.

## In-App Recording / STT

If the app needs raw audio or custom speech-to-text:
- Request `RECORD_AUDIO` permission.
- Use `AudioRecord` or MediaRecorder.
- Feed audio to a local STT engine (Vosk, Whisper, etc.) or cloud API.
- This is a separate code path from IME voice input.

## Common IME Issues on OPPO Watch

| Symptom | Cause | Fix |
|---|---|---|
| Keyboard doesn't appear | `EditText` not focusable | Check `focusable`, `focusableInTouchMode` |
| Keyboard appears but no voice mic | System IME lacks voice | Check IME capabilities, fallback to in-app STT |
| IME steals focus unexpectedly | Multiple focusable views | Review layout focus order |
| Voice result not committed | IME action mismatch | Verify `OnEditorActionListener` |

## Important

Do not use private/vendor-specific voice APIs (e.g., OPPO proprietary speech
APIs) unless the user explicitly requests reverse-engineering or experimentation.
These APIs are undocumented, unstable, and may break across firmware versions.
