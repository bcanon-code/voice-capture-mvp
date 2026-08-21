# 003 — Windows Cleanup Script

Output ID: VOICE-CAPTURE-MVP-20260821-O03

## Goal

Process raw `.txt` files from iCloud Drive into cleaned Markdown files using local Ollama.

## Scope

Included:

- Read `.txt` files from Voice Inbox
- Apply cleanup prompt
- Call Ollama
- Save `.md` output
- Archive raw `.txt`
- Move failed files to failed folder
- Log each run

## Inputs

Script:

```text
C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1
```

Prompt:

```text
C:\repo\claude\00-home\voice-capture-mvp\prompts\cleanup-prompt.md
```

Optional local config:

```text
C:\repo\claude\00-home\voice-capture-mvp\config\voice-capture.config.ps1
```

## Steps

1. Confirm the iCloud inbox folder exists.
2. Confirm at least one `.txt` file exists.
3. Confirm Ollama is available.
4. Confirm the configured model is installed.
5. Run the script with `-WhatIfMode`.
6. Run the script normally.
7. Inspect cleaned output.
8. Inspect archive and logs.

## Definition of Done

```text
Script runs without PowerShell errors
Cleaned Markdown is created
Raw file is archived
Log file records success
Failed files are preserved
```

## Claude Code Handoff Prompt

```text
You are working in C:\repo\claude\00-home\voice-capture-mvp.

Goal:
Verify and improve scripts\Clean-VoiceNotes.ps1 for the current local path.

Known iPhone inbox path:
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox

Tasks:
1. Inspect scripts\Clean-VoiceNotes.ps1.
2. Inspect prompts\cleanup-prompt.md.
3. Inspect config\voice-capture.config.example.ps1.
4. Confirm generated/private files are excluded by .gitignore.
5. Run PowerShell syntax checks where possible.
6. Do not process or expose private note contents unless explicitly asked.
7. Suggest the next safest manual test command.
```

## Verification Commands

Check Ollama:

```powershell
ollama --version
ollama list
```

Run script dry verification:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1" -WhatIfMode
```

Run script:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1"
```

## Notes / Risks

- The first model call may be slow.
- If model is missing, run `ollama pull qwen2.5:7b` or update config.
- Keep raw and cleaned outputs outside the repo.
