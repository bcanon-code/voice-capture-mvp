\
# 006 — Confirm & Harden the End-to-End Manual Pipeline Run

Output ID: VOICE-CAPTURE-MVP-20260821-O06

## 1. Checkpoint Name

**Checkpoint 006 — Confirm & Harden the End-to-End Manual Pipeline Run**

## 2. Objective

Harden the manual voice-note cleanup pipeline so real note processing finishes with clear, auditable outcomes, then prove the end-to-end MVP loop with the currently pending iCloud voice-note files.

The checkpoint should answer:

```text
Can the core MVP process real iPhone-dropped notes without silent partial completion, lost raw files, or overwritten cleaned output?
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

Current verified status from the latest repo assessment:

```text
Checkpoint 005 is complete and committed.
The repo is clean and pushed.
Test-VoiceCaptureProject.ps1 passes 11/11 checks.
Clean-VoiceNotes.ps1 exists and is PowerShell syntax-valid.
Ollama is installed.
The iCloud Voice Inbox is reachable.
Two raw .txt files are pending in the iCloud Voice Inbox.
A prior real run created a cleaned Markdown file but did not archive the matching raw file.
The log stopped after Processing: and has no SUCCESS, ARCHIVED, FAILED, SUMMARY, or END marker.
```

This makes the highest-value next step proving and hardening the actual product loop. More CI/CD, scheduling, routing, categories, or Obsidian work should wait until the manual pipeline is reliable.

## 4. In Scope

Implement the smallest safe hardening needed for a reliable manual run.

Expected files:

```text
docs/checkpoints/006-confirm-harden-end-to-end-manual-run.md
scripts/Clean-VoiceNotes.ps1
README.md
```

Possibly inspect, but avoid changing unless necessary:

```text
scripts/Test-VoiceCaptureProject.ps1
prompts/cleanup-prompt.md
config/voice-capture.config.example.ps1
docs/checkpoints.md
docs/checkpoints/005-one-command-cicd-safety-check.md
```

Functional scope:

```text
Add final run summary logging
Track found / processed / archived / failed / skipped counts
Ensure each file reaches a clear terminal log state
Avoid silently overwriting existing cleaned Markdown output
Preserve raw files on failure
Run one controlled manual real processing pass against pending notes when safe
Verify results using metadata/counts only
Keep existing one-command validation passing
```

## 5. Out of Scope

Do not add:

```text
Task Scheduler automation
iPhone Shortcut changes
Category/routing features
Obsidian integration
Database storage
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

Do not process, print, summarize, or expose private dictated note contents in the report.

## 6. Likely Files or Components Involved

Primary implementation file:

```text
scripts/Clean-VoiceNotes.ps1
```

Checkpoint specification:

```text
docs/checkpoints/006-confirm-harden-end-to-end-manual-run.md
```

Documentation update:

```text
README.md
```

Validation script:

```text
scripts/Test-VoiceCaptureProject.ps1
```

Runtime folders outside the repo, for metadata-only verification:

```text
C:\private\voice-capture\cleaned
C:\private\voice-capture\archive-raw
C:\private\voice-capture\failed
C:\private\voice-capture\logs
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
```

## 7. Ordered Implementation Plan

### Step 1 — Verify live repository state

Before changing files, inspect the current repository state.

Confirm:

```text
Current branch
Working tree status
Latest commit
Whether this checkpoint file already exists
Whether scripts/Clean-VoiceNotes.ps1 has changed since the latest planning assessment
Whether scripts/Test-VoiceCaptureProject.ps1 -CI still passes
```

Treat verified live repository evidence as authoritative when it conflicts with this document.

### Step 2 — Add this checkpoint document

Create:

```text
docs/checkpoints/006-confirm-harden-end-to-end-manual-run.md
```

Use this document as the implementation specification.

### Step 3 — Inspect current cleanup script behavior

Inspect `scripts/Clean-VoiceNotes.ps1`.

Identify where it currently:

```text
Finds .txt files
Creates output .md filename
Calls Ollama
Writes cleaned Markdown
Moves raw file to archive
Moves failed files to failed
Logs START / SUCCESS / FAILED / END states
```

Do not refactor the whole script. Make the smallest safe changes.

### Step 4 — Add explicit run counters and final summary

Add counters such as:

```text
found
processed
archived
failed
skipped
```

Every script run should end with a summary log similar to:

```text
SUMMARY: Found=2 Processed=2 Archived=2 Failed=0 Skipped=0
END Voice Capture cleanup
```

The exact wording can follow the existing logging style, but it must be easy to identify in logs.

### Step 5 — Ensure each file has a terminal state

Each file should log one of these terminal outcomes:

```text
SUCCESS
ARCHIVED
FAILED
SKIPPED
```

Expected behavior:

```text
If processing succeeds:
  log SUCCESS
  move raw file to archive
  log ARCHIVED

If processing fails before archive:
  log FAILED
  move raw file to failed if safe
  log MOVED TO FAILED or preserve raw with a clear message

If file is intentionally not processed:
  log SKIPPED with reason
```

Do not leave a file with only `Processing:` and no final state unless the entire PowerShell process is externally killed. Even then, the next run should handle the remaining raw file safely.

### Step 6 — Prevent silent overwrite of cleaned Markdown

The latest assessment identified duplicate-processing risk because a raw file still exists after a cleaned output was already created.

Change output behavior so existing `.md` files are not silently overwritten.

Recommended behavior:

```text
If intended output .md already exists:
  create a unique filename with a rerun timestamp
```

Example:

```text
2026-08-20_16-30-25.md
2026-08-20_16-30-25--rerun-20260821-145500.md
```

Alternative acceptable behavior:

```text
Skip the file with a clear SKIPPED log
```

Preferred default: unique rerun filename, because it preserves both the original cleaned output and the newly generated cleaned output.

### Step 7 — Keep raw-file safety

Raw input files should never be deleted.

Acceptable raw-file states after processing:

```text
Archived after successful processing
Moved to failed after failed processing
Still in inbox only if intentionally skipped or externally interrupted
```

Any non-archived raw file should have a log message explaining why.

### Step 8 — Update README lightly

Add or update a short manual-run troubleshooting section:

```text
Run local validation first
Run Clean-VoiceNotes.ps1 manually
Check cleaned/archive-raw/failed/logs by counts and filenames
Confirm latest log has SUMMARY and END
```

Keep README changes concise.

### Step 9 — Run focused automated validation

Run:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

This must pass before the real manual run.

### Step 10 — Run one controlled real manual pass

Only after validation passes, run the cleanup script once:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Clean-VoiceNotes.ps1"
```

Do not print private note contents.

### Step 11 — Verify by metadata only

Inspect counts and filenames only.

Check:

```text
C:\private\voice-capture\cleaned
C:\private\voice-capture\archive-raw
C:\private\voice-capture\failed
C:\private\voice-capture\logs
```

Verify the latest log contains:

```text
START
Processing
SUCCESS or FAILED or SKIPPED for each candidate file
ARCHIVED for successful files
SUMMARY
END
```

## 8. Validation

Required automated validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

Required manual validation:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Clean-VoiceNotes.ps1"
```

Required metadata-only inspection after manual run:

```powershell
Get-ChildItem "C:\private\voice-capture\cleaned" -File
Get-ChildItem "C:\private\voice-capture\archive-raw" -File
Get-ChildItem "C:\private\voice-capture\failed" -File
Get-ChildItem "C:\private\voice-capture\logs" -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1
```

Do not display private note contents.

Acceptable report evidence:

```text
Counts
Filenames
Log status markers
Exit codes
Validation pass/fail results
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
docs/checkpoints/006-confirm-harden-end-to-end-manual-run.md exists
scripts/Clean-VoiceNotes.ps1 emits a final SUMMARY line
scripts/Clean-VoiceNotes.ps1 emits an END line
Each candidate file logs SUCCESS+ARCHIVED, FAILED, or SKIPPED
Existing cleaned Markdown files are not silently overwritten
Raw input files are never deleted
Failed processing preserves the raw file in failed or leaves it recoverable with clear logging
Test-VoiceCaptureProject.ps1 -CI passes
One real manual run is performed when safe
The pending real notes are either archived after success, moved to failed after failure, or explicitly skipped with a clear reason
No files are lost
No private note contents are printed in the implementation report
README documents the manual verification workflow
No commit or push is performed unless explicitly authorized
```

## 10. Material Assumptions and Verification Needs

Assumptions to verify before implementation:

```text
Repository root is C:\repo\claude\00-home\voice-capture-mvp
Current branch is main
Working tree is clean or unrelated changes are preserved
Checkpoint 005 remains committed
PowerShell 7 / pwsh is available
Ollama is installed and accessible on PATH
The iCloud Voice Inbox path remains:
C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox
```

Known verification gap from planning:

```text
The GitHub Actions workflow was implemented in Checkpoint 005 but had not been manually verified on GitHub at the time of the latest repo assessment.
```

This gap is deferred unless implementation naturally triggers or observes GitHub Actions status. Do not expand this checkpoint into GitHub Actions troubleshooting unless it blocks this checkpoint.
