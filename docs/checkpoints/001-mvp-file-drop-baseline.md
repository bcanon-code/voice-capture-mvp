# 001 — MVP File-Drop Baseline

Output ID: VOICE-CAPTURE-MVP-20260821-O01

## Goal

Prove the simplest reliable workflow before adding automation.

```text
iPhone Apple Dictation
→ iOS Shortcut
→ iCloud Drive .txt file
→ Windows PowerShell script
→ Ollama local AI cleanup
→ cleaned Markdown output
```

## Scope

Included:

- iPhone dictation capture
- iCloud Drive file drop
- Windows manual cleanup script
- Ollama local model cleanup
- Markdown output
- Raw file archive

Excluded for MVP:

- Public API
- DuckDNS
- Cloudflare Tunnel
- Tailscale
- Task Scheduler automation
- Database
- Obsidian integration

## Inputs

iPhone save folder:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
```

Project folder:

```text
C:\repo\claude\00-home\voice-capture-mvp
```

Private output folder:

```text
C:\private\voice-capture
```

## Steps

1. Confirm the iPhone Shortcut saves `.txt` files into the Voice Inbox folder.
2. Confirm Windows can see those files in File Explorer.
3. Confirm Ollama works from PowerShell.
4. Run `scripts\Clean-VoiceNotes.ps1` manually.
5. Confirm cleaned Markdown appears in `C:\private\voice-capture\cleaned`.
6. Confirm raw files move to `C:\private\voice-capture\archive-raw`.

## Definition of Done

```text
3 dictated .txt files appear in the Voice Inbox folder
3 cleaned .md files appear in the cleaned folder
3 raw .txt files move to archive-raw
0 raw files are deleted
0 files are accidentally committed to git
```

## Claude Code Handoff Prompt

```text
You are working in C:\repo\claude\00-home\voice-capture-mvp.

Goal:
Verify the MVP file-drop voice capture workflow.

Tasks:
1. Inspect the repo structure.
2. Confirm scripts\Clean-VoiceNotes.ps1 exists.
3. Confirm config\voice-capture.config.example.ps1 uses:
   C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
4. Check whether config\voice-capture.config.ps1 exists.
5. Do not expose or commit private dictated notes.
6. Run a dry verification where possible.
7. Report exact next commands for the user to run manually.
```

## Verification

Run:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1" -WhatIfMode
```

Then run without `-WhatIfMode` after confirming files exist:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1"
```

## Notes / Risks

- iCloud Drive sync can be delayed.
- Ollama must be installed and available in PATH.
- The model name must match an installed Ollama model.
- Keep generated notes outside the repo.
