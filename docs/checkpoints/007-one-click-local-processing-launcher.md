\
# 007 — One-Click Local Processing Launcher

Output ID: VOICE-CAPTURE-MVP-20260822-O07

## 1. Checkpoint Name

**Checkpoint 007 — One-Click Local Processing Launcher**

## 2. Objective

Add a low-cognitive-load Windows launcher so the user can process pending iPhone voice notes with one obvious action instead of remembering or retyping the PowerShell cleanup command.

The checkpoint should answer:

```text
Can the user process voice notes from Windows with a single obvious launcher while keeping the existing cleanup script as the source of truth?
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
The manual pipeline is now treated as reliable enough to reduce execution friction.
The user wants the next checkpoint outside CI/CD.
The project should remain low cognitive load for a busy solo owner developer.
```

The next logical step from the original MVP path is **semi-automatic execution**, not full scheduling yet.

This checkpoint intentionally adds a simple local launcher and optional desktop shortcut before Task Scheduler or background automation. That preserves user control while making the workflow easier to use daily.

## 4. In Scope

Implement the smallest useful Windows launcher layer.

Expected files:

```text
docs/checkpoints/007-one-click-local-processing-launcher.md
scripts/Start-VoiceCapture.ps1
scripts/Install-VoiceCaptureShortcut.ps1
README.md
```

Possibly inspect, but avoid changing unless necessary:

```text
scripts/Clean-VoiceNotes.ps1
scripts/Test-VoiceCaptureProject.ps1
docs/checkpoints/006-confirm-harden-end-to-end-manual-run.md
config/voice-capture.config.example.ps1
```

Functional scope:

```text
Add a one-command wrapper script for manual processing
Keep Clean-VoiceNotes.ps1 as the processing source of truth
Show clear success/failure status
Show useful output/log locations
Preserve the cleanup script exit code where practical
Add an idempotent desktop shortcut installer
Document the one-click workflow
Keep Test-VoiceCaptureProject.ps1 -CI passing
```

## 5. Out of Scope

Do not add:

```text
Task Scheduler automation
Always-on watcher
Background service
Tray app
GUI application
iPhone Shortcut changes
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

Do not duplicate the cleanup logic from `Clean-VoiceNotes.ps1`.

Do not process, print, summarize, or expose private dictated note contents in implementation reports.

## 6. Likely Files or Components Involved

Primary new launcher:

```text
scripts/Start-VoiceCapture.ps1
```

Shortcut installer:

```text
scripts/Install-VoiceCaptureShortcut.ps1
```

Existing processing engine:

```text
scripts/Clean-VoiceNotes.ps1
```

Checkpoint specification:

```text
docs/checkpoints/007-one-click-local-processing-launcher.md
```

Documentation update:

```text
README.md
```

Validation script:

```text
scripts/Test-VoiceCaptureProject.ps1
```

Possible runtime/output folders referenced for user visibility only:

```text
C:\private\voice-capture\cleaned
C:\private\voice-capture\archive-raw
C:\private\voice-capture\failed
C:\private\voice-capture\logs
```

## 7. Ordered Implementation Plan

### Step 1 — Verify live repository state

Before changing files, inspect the current repository state.

Confirm:

```text
Current branch
Working tree status
Latest commit
Whether checkpoint 006 exists and appears complete
Whether scripts/Clean-VoiceNotes.ps1 exists
Whether scripts/Test-VoiceCaptureProject.ps1 -CI currently passes
Whether scripts/Start-VoiceCapture.ps1 already exists
Whether scripts/Install-VoiceCaptureShortcut.ps1 already exists
```

Treat verified live repository evidence as authoritative when it conflicts with this document.

### Step 2 — Add this checkpoint document

Create:

```text
docs/checkpoints/007-one-click-local-processing-launcher.md
```

Use this document as the primary implementation specification.

### Step 3 — Add `Start-VoiceCapture.ps1`

Create a wrapper script:

```text
scripts/Start-VoiceCapture.ps1
```

Expected behavior:

```text
Resolve the repository root from the script location
Locate scripts/Clean-VoiceNotes.ps1
Run Clean-VoiceNotes.ps1
Report whether the run appears successful
Show useful folder paths for cleaned/archive/failed/logs
Do not print note contents
Exit non-zero when the cleanup script fails
```

Recommended low-cognitive-load behavior:

```text
Print a clear header
Print the command being run
Run the cleanup script
Print a clear completion result
Print where to look next:
  cleaned folder
  archive folder
  failed folder
  logs folder
Pause before closing by default when launched interactively
Allow a parameter to skip pause for CLI/automation use
```

Suggested parameters:

```text
-NoPause
-OpenCleanedFolder
-OpenLatestLog
```

These parameters are optional but useful if simple to implement.

### Step 4 — Add `Install-VoiceCaptureShortcut.ps1`

Create:

```text
scripts/Install-VoiceCaptureShortcut.ps1
```

Expected behavior:

```text
Create or update a Desktop shortcut named "Run Voice Capture"
Target PowerShell 7 / pwsh when available
Run scripts/Start-VoiceCapture.ps1
Keep the terminal visible long enough to read the result
Be safe and idempotent when run multiple times
Print the shortcut path created or updated
```

Preferred target behavior:

```text
pwsh -NoProfile -ExecutionPolicy Bypass -File "<repo>\scripts\Start-VoiceCapture.ps1"
```

If `pwsh` is not available, either fail clearly or use the existing project convention from the repo. Do not introduce new tooling.

### Step 5 — Keep cleanup logic centralized

`Start-VoiceCapture.ps1` should not reimplement:

```text
Finding inbox files
Calling Ollama
Writing Markdown
Archiving raw files
Moving failed files
```

It should call `Clean-VoiceNotes.ps1` and report the result.

### Step 6 — Update validation if needed

If `Test-VoiceCaptureProject.ps1` checks all `scripts/*.ps1` syntax automatically, no change may be needed.

If it has a fixed list of scripts, update it so the new scripts are syntax-checked.

Do not broaden validation beyond this checkpoint.

### Step 7 — Update README lightly

Add a short section for the everyday workflow:

```text
Run local validation when changing the repo
Install the desktop shortcut once
Double-click "Run Voice Capture" when ready to process notes
Check cleaned/archive/failed/log folders if needed
```

Keep the README update concise.

### Step 8 — Validate

Run:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

Run the launcher in no-pause mode:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Start-VoiceCapture.ps1" -NoPause
```

Run the shortcut installer:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Install-VoiceCaptureShortcut.ps1"
```

Manually verify the shortcut exists on the Desktop.

If safe and reasonable, test the shortcut by double-clicking it. Do not print or expose note contents in the report.

## 8. Validation

Required automated validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

Required launcher validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Start-VoiceCapture.ps1" -NoPause
```

Required shortcut installer validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Install-VoiceCaptureShortcut.ps1"
```

Manual validation:

```text
Confirm Desktop shortcut "Run Voice Capture" exists
Confirm shortcut target points to the repo launcher
Optionally double-click shortcut and verify the launcher opens/runs
Confirm no private note contents are printed in implementation report
```

Acceptable report evidence:

```text
Commands run
Exit codes
PASS/FAIL output
Shortcut path
Folder paths
Counts and filenames only when needed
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
docs/checkpoints/007-one-click-local-processing-launcher.md exists
scripts/Start-VoiceCapture.ps1 exists
scripts/Install-VoiceCaptureShortcut.ps1 exists
Start-VoiceCapture.ps1 calls Clean-VoiceNotes.ps1 instead of duplicating cleanup logic
Start-VoiceCapture.ps1 reports clear success/failure status
Start-VoiceCapture.ps1 shows useful output/log folder locations
Start-VoiceCapture.ps1 supports non-interactive/no-pause usage or equivalent
Install-VoiceCaptureShortcut.ps1 creates or updates a Desktop shortcut named "Run Voice Capture"
The shortcut targets the launcher safely using PowerShell
README documents the one-click workflow
Test-VoiceCaptureProject.ps1 -CI passes
No new tools, subscriptions, services, background watchers, or scheduled tasks are added
No private dictated note contents are printed in the implementation report
No commit or push is performed unless explicitly authorized
```

## 10. Material Assumptions and Verification Needs

Assumptions to verify before implementation:

```text
Repository root is C:\repo\claude\00-home\voice-capture-mvp
Checkpoint 006 is complete and checked in
Current branch is main unless the user intentionally works on another branch
Working tree is clean or unrelated changes are preserved
PowerShell 7 / pwsh is available
scripts/Clean-VoiceNotes.ps1 is the current processing source of truth
```

If Checkpoint 006 is not actually present in the live repository, stop and report the discrepancy before implementing this checkpoint.

If the live repo already has a launcher script, inspect it and either reuse/update it minimally or report that the checkpoint is partially complete.
