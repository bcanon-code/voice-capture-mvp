# Voice Capture MVP

## Goal

Capture dictated notes on iPhone, save the raw text to iCloud Drive, clean them locally on Windows with Ollama, and save cleaned Markdown files.

## Workflow

```text
iPhone Apple Dictation
→ iOS Shortcut
→ iCloud Drive Voice Inbox
→ Windows PowerShell cleanup script
→ Ollama local AI model
→ cleaned Markdown output
```

## Folder layout

Project files live here:

```text
C:\repo\claude\00-home\voice-capture-mvp\
  README.md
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

Private, local-only output lives here by default (cleaned Markdown and logs only):

```text
C:\private\voice-capture\
  cleaned\
  logs\
```

Raw `.txt` files stay inside iCloud Drive at every stage — they are never moved to a local folder, which avoids the iCloud "this file will no longer be available in iCloud Drive" move prompt:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\
  Voice Inbox\      (iPhone Shortcut saves new raw notes here)
  Voice Archive\    (successfully processed raw notes)
  Voice Failed\     (raw notes that failed processing)
```

## Prerequisites

1. iCloud Drive for Windows is installed and syncing.
2. iPhone Shortcut saves `.txt` files into the Voice Inbox folder.
3. Ollama is installed on Windows.
4. A local model is available, for example:

```powershell
ollama pull qwen2.5:7b
```

## Install

Copy this project folder to:

```text
C:\repo\claude\00-home\voice-capture-mvp
```

Create the private output folders (the iCloud `Voice Archive` and `Voice Failed` folders are created automatically by the script if missing):

```powershell
New-Item -ItemType Directory -Path "C:\private\voice-capture\cleaned" -Force
New-Item -ItemType Directory -Path "C:\private\voice-capture\logs" -Force
```

Optional but recommended: create your local config file from the example:

```powershell
Copy-Item `
  "C:\repo\claude\00-home\voice-capture-mvp\config\voice-capture.config.example.ps1" `
  "C:\repo\claude\00-home\voice-capture-mvp\config\voice-capture.config.ps1"
```

## Run manually

From PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1"
```

## One-click run

For everyday use, install a Desktop shortcut once:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Install-VoiceCaptureShortcut.ps1"
```

This creates or updates a "Run Voice Capture" shortcut on the Desktop (safe to re-run any time). Double-click it whenever you want to process pending notes — it runs `Clean-VoiceNotes.ps1`, prints a clear success/failure result, and pauses so you can read it.

To run the same launcher from PowerShell without installing the shortcut:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Start-VoiceCapture.ps1"
```

Add `-NoPause` for non-interactive use. If anything goes wrong, check the cleaned, iCloud archive, iCloud failed, and logs folders the launcher prints.

## Success test

Create three dictated notes from iPhone.

Then run the script.

Success means:

```text
3 raw .txt files found in Voice Inbox
3 cleaned .md files created in C:\private\voice-capture\cleaned
3 raw .txt files moved to Voice Archive inside iCloud Drive
0 files lost
```

## Manual run verification

After running `Clean-VoiceNotes.ps1`, confirm the run finished cleanly using metadata only (do not open cleaned or raw note files to "check" them as part of this workflow):

```powershell
Get-ChildItem "C:\private\voice-capture\cleaned" -File
Get-ChildItem "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive" -File
Get-ChildItem "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed" -File
Get-ChildItem "C:\private\voice-capture\logs" -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
```

The latest log file should contain, in order, `START`, one `SUCCESS`/`FAILED`/`SKIPPED` line per candidate file, `ARCHIVED` for each successful file, a `SUMMARY: Found=... Processed=... Archived=... Failed=... Skipped=...` line, and `END`. Each raw `.txt` file should end up archived, failed, or explicitly logged as skipped — never silently left behind with no matching log outcome. Existing cleaned `.md` output is never overwritten; a rerun for the same source file is saved as a `--rerun-<timestamp>.md` copy instead.

## Troubleshooting

### No files found

Confirm this folder exists and contains `.txt` files:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
```

### Ollama command not found

Open a new PowerShell window and run:

```powershell
ollama --version
```

If it fails, install or repair Ollama.

### Model not found

Run:

```powershell
ollama pull qwen2.5:7b
```

Or edit the config file and use a model you already have.

### Files go to Voice Failed

Open the latest log in:

```text
C:\private\voice-capture\logs
```

The script keeps failed raw files (inside iCloud Drive's `Voice Failed` folder) instead of deleting them.

## Safety rules

- Raw input files are never deleted.
- Successfully processed raw files are moved to `Voice Archive` inside iCloud Drive (never to a local folder, so no iCloud move prompt appears).
- Failed files are moved to `Voice Failed` inside iCloud Drive.
- Cleaned Markdown is saved locally and separately.
- No public endpoint, router port, DuckDNS, Cloudflare, or Tailscale is required for this MVP.


## Validate before commit

Before committing changes (including changes made by Claude Code), run the one-command local validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1"
```

This checks that required project files exist, that all scripts under `scripts\` parse without PowerShell syntax errors, and that no private/generated files (local config, logs, `cleaned\`, `archive-raw\`, `failed\`) are tracked by git.

After pushing, confirm GitHub Actions is green. The workflow in `.github\workflows\ci.yml` runs the same script on a Windows runner:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

CI does not process private notes, require iCloud Drive, or require Ollama.

## Checkpoints

Use the checkpoint file to validate the MVP in order:

```text
C:\repo\claude\00-home\voice-capture-mvp\docs\checkpoints.md
```

Do not add automation until the three-note MVP test passes.

## Planning and implementation workflow

Use this split going forward:

```text
ChatGPT Project chat = planning, decisions, architecture, prompts, checkpoint definitions
Claude Code = repo inspection, script edits, local runs, implementation handoffs
```

Checkpoint docs live in:

```text
docs\checkpoints\
```

Use the numbered checkpoint convention:

```text
000-README.md
001-<checkpoint-name>.md
002-<checkpoint-name>.md
003-<checkpoint-name>.md
```

Each checkpoint should include:

```text
Goal
Scope
Inputs
Steps
Definition of Done
Claude Code Handoff Prompt
Verification
Notes / Risks
```

Project ID:

```text
VOICE-CAPTURE-MVP
```
