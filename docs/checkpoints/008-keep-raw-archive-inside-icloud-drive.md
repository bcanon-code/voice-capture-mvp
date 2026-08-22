\
# 008 — Keep Raw Archive Inside iCloud Drive

Output ID: VOICE-CAPTURE-MVP-20260822-O08

## 1. Checkpoint Name

**Checkpoint 008 — Keep Raw Archive Inside iCloud Drive**

## 2. Objective

Fix the blocking iCloud Drive confirmation popup that appears when the one-click launcher processes a raw voice-note file and moves it from iCloud Drive to a local `C:\private` archive folder.

The checkpoint should answer:

```text
Can the one-click voice capture shortcut finish without an iCloud Drive prompt by keeping raw archived and failed files inside iCloud Drive?
```

## 3. Context and Rationale

The project is a Windows PowerShell MVP for:

```text
iPhone Apple Dictation
→ iOS Shortcut
→ iCloud Drive .txt file
→ Windows PowerShell cleanup script
→ Ollama/local AI cleanup
→ cleaned Markdown output
```

Current planning assumptions from the latest conversation:

```text
Checkpoint 005 is complete and committed.
Checkpoint 006 is complete and checked in.
Checkpoint 007 is complete and checked in.
The one-click local processing launcher exists.
Running the shortcut currently triggers an iCloud Drive popup.
```

Observed blocking popup:

```text
If you move file '2026-08-22_06-40-50.txt', it will be moved to this PC and will no longer be available in iCloud Drive on any of your devices. Would you still like to move it?
```

Likely cause based on the current design:

```text
Clean-VoiceNotes.ps1 processes a file from the iCloud Voice Inbox
→ then moves the raw .txt file out of iCloud Drive
→ into a local C:\private\voice-capture\archive-raw or failed folder
→ iCloud for Windows prompts because the file is leaving iCloud Drive
```

This checkpoint is the smallest high-value reliability fix after the one-click launcher. It should not expand into scheduling, routing, UI, or new tooling.

## 4. In Scope

Implement the smallest safe change needed to avoid the iCloud popup.

Expected files:

```text
docs/checkpoints/008-keep-raw-archive-inside-icloud-drive.md
scripts/Clean-VoiceNotes.ps1
config/voice-capture.config.example.ps1
README.md
```

Possibly inspect, but avoid changing unless necessary:

```text
scripts/Start-VoiceCapture.ps1
scripts/Install-VoiceCaptureShortcut.ps1
scripts/Test-VoiceCaptureProject.ps1
docs/checkpoints/007-one-click-local-processing-launcher.md
```

Functional scope:

```text
Keep successfully processed raw .txt files inside iCloud Drive
Keep failed raw .txt files inside iCloud Drive
Create iCloud archive and failed folders if missing
Keep cleaned Markdown local
Keep logs local
Preserve duplicate-safe cleaned Markdown behavior
Preserve clear summary/end logging
Keep one-click launcher behavior working
Keep Test-VoiceCaptureProject.ps1 -CI passing
```

Recommended default iCloud raw-file folders:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed
```

Recommended local output folders:

```text
C:\private\voice-capture\cleaned
C:\private\voice-capture\logs
```

## 5. Out of Scope

Do not add:

```text
Task Scheduler automation
Always-on watcher
Background service
Tray app
GUI application
iPhone Shortcut redesign
Category/routing features
Obsidian integration
Database/indexing
Public API
Tailscale
DuckDNS
Cloudflare Tunnel
GitHub Actions changes unless existing validation requires it
Claude Code GitHub Action
New tools
New subscriptions
Large refactoring
Unrelated cleanup
```

Do not process, print, summarize, or expose private dictated note contents in implementation reports.

## 6. Likely Files or Components Involved

Primary processing script:

```text
scripts/Clean-VoiceNotes.ps1
```

Configuration example:

```text
config/voice-capture.config.example.ps1
```

Checkpoint specification:

```text
docs/checkpoints/008-keep-raw-archive-inside-icloud-drive.md
```

Documentation update:

```text
README.md
```

Launcher to verify after the fix:

```text
scripts/Start-VoiceCapture.ps1
```

Validation script:

```text
scripts/Test-VoiceCaptureProject.ps1
```

Runtime folders involved:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed
C:\private\voice-capture\cleaned
C:\private\voice-capture\logs
```

## 7. Ordered Implementation Plan

### Step 1 — Verify live repository state

Before changing files, inspect current repository state.

Confirm:

```text
Current branch
Working tree status
Latest commit
Checkpoint 007 exists and appears complete
scripts/Clean-VoiceNotes.ps1 exists
scripts/Start-VoiceCapture.ps1 exists
scripts/Test-VoiceCaptureProject.ps1 -CI currently passes
```

Treat verified live repository evidence as authoritative when it conflicts with this document.

### Step 2 — Add this checkpoint document

Create:

```text
docs/checkpoints/008-keep-raw-archive-inside-icloud-drive.md
```

Use this document as the primary implementation specification.

### Step 3 — Inspect current raw archive behavior

Inspect `scripts/Clean-VoiceNotes.ps1`.

Identify where it currently:

```text
Defines archive and failed directories
Creates output/runtime directories
Moves successfully processed raw .txt files
Moves failed raw .txt files
Logs archived/failed outcomes
```

Do not refactor the full script. Make the smallest safe change.

### Step 4 — Add iCloud archive and failed path support

Add or update configuration variables so the script supports:

```text
ICloudInbox
ICloudArchive
ICloudFailed
OutputRoot
CleanedDir
LogsDir
```

Recommended defaults:

```powershell
$ICloudInbox = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox"
$ICloudArchive = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive"
$ICloudFailed = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed"
$OutputRoot = "C:\private\voice-capture"
```

Keep cleaned output and logs local:

```text
C:\private\voice-capture\cleaned
C:\private\voice-capture\logs
```

### Step 5 — Move raw files within iCloud Drive

Change successful raw-file movement from:

```text
iCloud Voice Inbox
→ C:\private\voice-capture\archive-raw
```

to:

```text
iCloud Voice Inbox
→ iCloud Voice Archive
```

Change failed raw-file movement from:

```text
iCloud Voice Inbox
→ C:\private\voice-capture\failed
```

to:

```text
iCloud Voice Inbox
→ iCloud Voice Failed
```

This keeps the raw file within iCloud Drive and should avoid the popup that appears when the file is moved to this PC.

### Step 6 — Create iCloud archive/failed folders if missing

Ensure these folders are created when missing:

```text
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed
```

Do not require the user to create them manually.

### Step 7 — Preserve existing safety behavior

Keep existing behavior from prior checkpoints:

```text
Do not silently overwrite cleaned Markdown output
Emit clear SUCCESS / ARCHIVED / FAILED / SKIPPED markers
Emit final SUMMARY and END lines
Never delete raw input files
Do not print private note contents
```

If the archive destination already contains a same-name raw file, use existing duplicate-safe naming behavior or add equivalent duplicate-safe naming for archive/failed files.

### Step 8 — Update config example and README

Update:

```text
config/voice-capture.config.example.ps1
```

to document the new raw archive and failed folder defaults.

Update `README.md` lightly to explain:

```text
Raw .txt files stay inside iCloud Drive
Cleaned Markdown and logs stay local
This avoids iCloud Drive move prompts during one-click processing
```

Keep README changes concise.

### Step 9 — Validate repository hygiene

Run:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

This must pass.

### Step 10 — Validate one-click path with a test note

Use one real or intentionally created test `.txt` note in the iCloud Voice Inbox.

Run the launcher:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Start-VoiceCapture.ps1" -NoPause
```

Then validate metadata only:

```text
No iCloud Drive popup appears
Cleaned Markdown exists under C:\private\voice-capture\cleaned
Raw .txt file moves to iCloud Voice Archive on success
Failed raw .txt file moves to iCloud Voice Failed on failure
Latest log shows SUCCESS/ARCHIVED or FAILED, plus SUMMARY and END
```

Do not print raw or cleaned note contents.

## 8. Validation

Required automated validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

Required launcher validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Start-VoiceCapture.ps1" -NoPause
```

Required metadata-only inspection after launcher run:

```powershell
Get-ChildItem "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive" -File
Get-ChildItem "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed" -File
Get-ChildItem "C:\private\voice-capture\cleaned" -File
Get-ChildItem "C:\private\voice-capture\logs" -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
```

Manual validation:

```text
Run the desktop shortcut or launcher
Confirm no iCloud Drive popup appears
Confirm the shortcut completes
Confirm the latest log has SUMMARY and END
```

Acceptable report evidence:

```text
Commands run
Exit codes
PASS/FAIL output
Shortcut/launcher status
Folder paths
Counts and filenames only when needed
Log status markers
```

Unacceptable report evidence:

```text
Raw dictated note contents
Cleaned note contents
Private note summaries
```

## 9. Acceptance Criteria

This checkpoint is complete when:

```text
docs/checkpoints/008-keep-raw-archive-inside-icloud-drive.md exists
Clean-VoiceNotes.ps1 no longer moves successful raw files to C:\private\voice-capture\archive-raw
Clean-VoiceNotes.ps1 no longer moves failed raw files to C:\private\voice-capture\failed
Successful raw files move to iCloud Voice Archive
Failed raw files move to iCloud Voice Failed
iCloud Voice Archive and iCloud Voice Failed are created if missing
Cleaned Markdown still saves to C:\private\voice-capture\cleaned
Logs still save to C:\private\voice-capture\logs
Duplicate-safe cleaned Markdown behavior is preserved
Run summary and END logging are preserved
Start-VoiceCapture.ps1 / Desktop shortcut processing completes without the iCloud Drive move prompt
Test-VoiceCaptureProject.ps1 -CI passes
README documents the updated raw-file archive model
No new tools, subscriptions, services, background watchers, or scheduled tasks are added
No private dictated note contents are printed in the implementation report
No commit or push is performed unless explicitly authorized
```

## 10. Material Assumptions and Verification Needs

Assumptions to verify before implementation:

```text
Repository root is C:\repo\claude\00-home\voice-capture-mvp
Checkpoint 007 is complete and checked in
Current branch is main unless the user intentionally works on another branch
Working tree is clean or unrelated changes are preserved
PowerShell 7 / pwsh is available
scripts/Clean-VoiceNotes.ps1 is the current processing source of truth
scripts/Start-VoiceCapture.ps1 exists and is the one-click launcher
The iCloud workflow root remains:
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows
```

If Checkpoint 007 is not actually present in the live repository, stop and report the discrepancy before implementing this checkpoint.

If the live repo already supports iCloud archive/failed folders, inspect the implementation and either validate it or make only the smallest needed adjustment.
