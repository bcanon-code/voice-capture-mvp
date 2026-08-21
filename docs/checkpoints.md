# Voice Capture MVP Checkpoints

## Purpose

Use this file to keep the MVP reliable, small, and testable.

The project is successful only when this basic loop works:

```text
iPhone Apple Dictation
→ iOS Shortcut
→ iCloud Drive Voice Inbox
→ Windows PowerShell cleanup script
→ Ollama local AI cleanup
→ cleaned Markdown file
```

Do not add APIs, tunnels, public URLs, databases, or background automation until the MVP checkpoints pass.

---

## Checkpoint 0 — Project files are in the right place

### Goal

Confirm the project is installed in the expected repo folder.

### Expected location

```text
C:\repo\claude\00-home\voice-capture-mvp
```

### Expected files

```text
C:\repo\claude\00-home\voice-capture-mvp\
  README.md
  .gitignore
  docs\
    checkpoints.md
  scripts\
    Clean-VoiceNotes.ps1
  prompts\
    cleanup-prompt.md
  config\
    voice-capture.config.example.ps1
  logs\
    .gitkeep
```

### Pass condition

- [ ] The project folder exists.
- [ ] `scripts\Clean-VoiceNotes.ps1` exists.
- [ ] `prompts\cleanup-prompt.md` exists.
- [ ] `config\voice-capture.config.example.ps1` exists.
- [ ] `docs\checkpoints.md` exists.

---

## Checkpoint 1 — iPhone saves raw dictation to iCloud Drive

### Goal

Confirm the iPhone Shortcut creates a `.txt` file in the correct iCloud Drive folder.

### Expected iCloud folder on Windows

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
```

### Test

Run the iPhone Shortcut and dictate:

```text
This is checkpoint one. The iPhone shortcut should save this as a raw text file in iCloud Drive.
```

### Pass condition

- [ ] A new `.txt` file appears in the Voice Inbox folder.
- [ ] The file opens on Windows.
- [ ] The dictated text is inside the file.
- [ ] The file name is timestamped or otherwise unique.
- [ ] No older note was overwritten.

### Stop if failing

Do not edit the PowerShell script yet. Fix the iPhone Shortcut or iCloud Drive sync first.

---

## Checkpoint 2 — Windows can see the iCloud folder

### Goal

Confirm Windows can read the same folder where the iPhone saves files.

### Test

In PowerShell:

```powershell
Test-Path "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox"
```

Expected result:

```text
True
```

Then run:

```powershell
Get-ChildItem "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox" -Filter "*.txt"
```

### Pass condition

- [ ] `Test-Path` returns `True`.
- [ ] At least one `.txt` file is listed after running the iPhone Shortcut.

### Stop if failing

Do not continue to Ollama cleanup yet. Fix iCloud for Windows path/sync first.

---

## Checkpoint 3 — Ollama works locally

### Goal

Confirm the local AI model can run before using the cleanup script.

### Test

In PowerShell:

```powershell
ollama --version
```

Then:

```powershell
ollama run qwen2.5:7b
```

Test prompt:

```text
Clean this note: remind me to test the iPhone voice capture workflow and confirm it creates Markdown.
```

Exit Ollama:

```text
/bye
```

### Pass condition

- [ ] `ollama --version` works.
- [ ] `ollama run qwen2.5:7b` starts the model.
- [ ] The model returns a cleaned response.

### Stop if failing

Install Ollama, open a new PowerShell window, or pull the model:

```powershell
ollama pull qwen2.5:7b
```

---

## Checkpoint 4 — Manual script run succeeds

### Goal

Confirm the PowerShell script processes one raw `.txt` file into one cleaned `.md` file.

### Test

Run:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1"
```

### Expected output folders

```text
C:\private\voice-capture\
  cleaned\
  archive-raw\
  failed\
  logs\
```

### Pass condition

- [ ] A cleaned `.md` file appears in `C:\private\voice-capture\cleaned`.
- [ ] The raw `.txt` file moves to `C:\private\voice-capture\archive-raw`.
- [ ] Nothing is lost.
- [ ] No file appears in `C:\private\voice-capture\failed`.
- [ ] A log file appears in `C:\private\voice-capture\logs`.

### Stop if failing

Open the newest log file in:

```text
C:\private\voice-capture\logs
```

Fix only the failing dependency. Do not add automation yet.

---

## Checkpoint 5 — Three-note MVP test

### Goal

Prove the workflow works more than once.

### Test notes

Create three iPhone dictation notes:

```text
1. Personal reminder
2. Work idea
3. Family or photo memory note
```

Then run:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1"
```

### Pass condition

- [ ] Three raw `.txt` files were created from iPhone.
- [ ] Three cleaned `.md` files were created on Windows.
- [ ] Three raw files were archived.
- [ ] Zero files were lost.
- [ ] Zero files failed.
- [ ] The cleaned Markdown is useful enough to read later.

### MVP success definition

The MVP is successful when:

```text
3 dictated notes become 3 cleaned Markdown files.
```

---

## Checkpoint 6 — Review output quality

### Goal

Decide whether the cleanup prompt/model is good enough.

### Review questions

- [ ] Did it preserve my intent?
- [ ] Did it avoid inventing details?
- [ ] Did it extract real action items?
- [ ] Did it keep names, dates, and places?
- [ ] Is the Markdown easy to scan?
- [ ] Would I actually use this again?

### Pass condition

- [ ] At least 2 of 3 cleaned notes are useful with little or no editing.

### If failing

Edit only:

```text
prompts\cleanup-prompt.md
```

Do not rewrite the whole script unless the script is the problem.

---

## Checkpoint 7 — Add convenience, not full automation

### Goal

Make the MVP easier to run without increasing risk.

### Recommended next step

Create a Windows desktop shortcut that runs:

```text
powershell.exe -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1"
```

### Pass condition

- [ ] Double-clicking the shortcut processes new notes.
- [ ] Logs still appear.
- [ ] Raw files still archive.
- [ ] Cleaned Markdown still appears.

---

## Only after all checkpoints pass

Consider Phase 2 improvements:

- [ ] Run script from Task Scheduler every 5 minutes.
- [ ] Add category selection in the iPhone Shortcut.
- [ ] Save different categories to different folders.
- [ ] Add a second cleanup prompt for emails or ChatGPT prompts.
- [ ] Add Obsidian/Markdown destination folder.
- [ ] Add local notifications.

Do **not** add these yet:

- [ ] DuckDNS
- [ ] Cloudflare Tunnel
- [ ] Tailscale Serve
- [ ] Public API endpoint
- [ ] Database
- [ ] Background service
- [ ] Multi-user access

---

## Troubleshooting quick map

### File does not appear in Windows

Problem area:

```text
iPhone Shortcut or iCloud Drive sync
```

Check:

```text
Files app on iPhone
→ iCloud Drive
→ Shortcuts
→ Voice Inbox
```

### Script says iCloud inbox not found

Problem area:

```text
Wrong Windows path
```

Fix:

```text
config\voice-capture.config.ps1
```

### Script says Ollama not found

Problem area:

```text
Ollama install or PATH
```

Fix:

```powershell
ollama --version
```

### File moved to failed

Problem area:

```text
Raw file, prompt file, model, or script runtime error
```

Check newest log:

```text
C:\private\voice-capture\logs
```

### Cleaned output is not useful

Problem area:

```text
Prompt or model choice
```

Fix:

```text
prompts\cleanup-prompt.md
```

---

## Current recommended status

Stay here until the MVP works:

```text
Manual run only
No public URL
No extra tools
No subscriptions
No router changes
```
