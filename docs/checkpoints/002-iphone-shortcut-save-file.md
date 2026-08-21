# 002 — iPhone Shortcut Save File

Output ID: VOICE-CAPTURE-MVP-20260821-O02

## Goal

Ensure the iPhone Shortcut reliably saves dictated text as timestamped `.txt` files.

## Scope

This checkpoint covers only the iPhone Shortcut and iCloud Drive save behavior.

## Inputs

Shortcut name:

```text
Voice Capture to File
```

Save destination:

```text
iCloud Drive
→ Shortcuts
→ Voice Inbox
```

Observed Windows path:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
```

## Steps

Shortcut action order:

```text
1. Dictate Text
2. Date
   - Current Date
3. Format Date
   - Custom
   - yyyy-MM-dd-HHmmss
4. Text
5. Save File
6. Show Notification
```

Save File settings:

```text
Save: Text
To: Shortcuts
Ask Where To Save: Off
Subpath: Voice Inbox/[Formatted Date]--voice-note.txt
Overwrite If File Exists: Off
```

Text block:

```text
Created: [Formatted Date]
Source: iPhone Apple Dictation
Status: raw
Category: inbox

[Dictated Text]
```

## Definition of Done

```text
Running the Shortcut creates a new .txt file
The filename starts with a timestamp
The file appears in iPhone Files app
The file appears on Windows after iCloud sync
The file contains the dictated text
```

## Claude Code Handoff Prompt

```text
This checkpoint is mostly on iPhone and cannot be fully executed from Claude Code.

In C:\repo\claude\00-home\voice-capture-mvp:
1. Confirm README and checkpoints document the expected Shortcut actions.
2. Confirm the configured Windows iCloud inbox path matches:
   C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
3. Do not modify scripts unless the path is wrong.
4. Provide a short verification checklist for the user.
```

## Verification

On iPhone:

```text
Files
→ iCloud Drive
→ Shortcuts
→ Voice Inbox
```

On Windows:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
```

## Notes / Risks

- If Format Date fails, delete and recreate the Date and Format Date actions.
- Use the real Date action, not a text value named “Current Date.”
- Leave overwrite off.
