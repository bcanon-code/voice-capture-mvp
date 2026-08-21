# 005 — One-Command CI/CD Safety Check

Output ID: VOICE-CAPTURE-MVP-20260821-O05

## 1. Checkpoint Name

**Checkpoint 005 — One-Command CI/CD Safety Check**

## 2. Objective

Add a low-cognitive-load CI/CD baseline for the Voice Capture MVP so a busy solo owner developer can verify Claude Code changes with one local command and one GitHub Actions check.

The checkpoint should answer:

```text
Did Claude Code break anything obvious or accidentally include private/generated files?
```

## 3. Context and Rationale

The project is an iPhone-to-Windows local AI voice capture MVP.

Current intended workflow:

```text
iPhone Apple Dictation
→ iOS Shortcut
→ iCloud Drive text file
→ Windows PowerShell cleanup script
→ Ollama/local AI cleanup
→ Markdown output
```

The project convention established in planning:

```text
ChatGPT Project chat = planning, architecture, checkpoint definitions, handoffs
Claude Code = repository inspection, file edits, local command execution, validation
```

The next highest-value step is not more feature work. The next step is safe change control so future Claude Code enhancements can be validated without relying on memory or manual inspection.

This checkpoint intentionally keeps CI/CD boring and deterministic. It does not add Claude Code GitHub Actions, auto-fix, auto-merge, deployment, Task Scheduler automation, or real voice-note processing in CI.

## 4. In Scope

Add or update only what is needed for a simple local + GitHub validation baseline.

Expected files:

```text
docs/checkpoints/005-one-command-cicd-safety-check.md
scripts/Test-VoiceCaptureProject.ps1
.github/workflows/ci.yml
README.md
.gitignore
```

The validation should check:

```text
Required project files exist
PowerShell scripts parse successfully
Checkpoint docs exist
Local private config is not tracked
Generated/private output files are not tracked
.gitignore protects expected local/private files
GitHub Actions runs the same validation script
```

## 5. Out of Scope

Do not add:

```text
Claude Code GitHub Action
automatic AI code review
auto-fix
auto-merge
deployment
Task Scheduler automation
Ollama execution in GitHub Actions
iCloud Drive dependency in GitHub Actions
real note processing in GitHub Actions
database
Obsidian integration
large refactoring
dependency changes
unrelated cleanup
```

## 6. Likely Files or Components Involved

Likely add:

```text
scripts/Test-VoiceCaptureProject.ps1
.github/workflows/ci.yml
docs/checkpoints/005-one-command-cicd-safety-check.md
```

Likely update:

```text
README.md
.gitignore
```

Existing files that may need inspection:

```text
scripts/Clean-VoiceNotes.ps1
prompts/cleanup-prompt.md
config/voice-capture.config.example.ps1
docs/checkpoints/000-README.md
```

## 7. Ordered Implementation Plan

### Step 1 — Verify current repository state

Before making changes, inspect only the files needed for this checkpoint.

Confirm whether these already exist:

```text
README.md
.gitignore
scripts/Clean-VoiceNotes.ps1
prompts/cleanup-prompt.md
config/voice-capture.config.example.ps1
docs/checkpoints/000-README.md
```

Treat live repository evidence as authoritative if it conflicts with this checkpoint document.

### Step 2 — Add this checkpoint document

Create:

```text
docs/checkpoints/005-one-command-cicd-safety-check.md
```

Use this document as the checkpoint specification, adjusting only if the live repository convention requires a minor naming or formatting change.

### Step 3 — Add local validation script

Create:

```text
scripts/Test-VoiceCaptureProject.ps1
```

The script should be safe to run locally and in GitHub Actions.

It should:

```text
Run from the repository root or resolve the repository root safely
Print clear PASS/FAIL messages
Exit 0 when all checks pass
Exit 1 when any required check fails
Avoid processing private voice notes
Avoid requiring iCloud Drive
Avoid requiring Ollama
Avoid requiring C:\private\voice-capture
Avoid modifying files
```

Recommended checks:

```text
README.md exists
.gitignore exists
scripts/Clean-VoiceNotes.ps1 exists
prompts/cleanup-prompt.md exists
config/voice-capture.config.example.ps1 exists
docs/checkpoints/000-README.md exists
docs/checkpoints/005-one-command-cicd-safety-check.md exists
All *.ps1 files under scripts parse without PowerShell syntax errors
config/voice-capture.config.ps1 is not tracked by git
Tracked files do not include private/generated paths:
  cleaned/
  archive-raw/
  failed/
  logs/*.log
  *.tmp
  *.bak
```

The script may inspect `git ls-files` when git is available. If git is not available locally, it should report a clear warning or failure depending on the implementation choice. For CI, git should be available.

### Step 4 — Add GitHub Actions workflow

Create:

```text
.github/workflows/ci.yml
```

The workflow should:

```text
Run on push to main
Run on pull_request
Use a Windows runner
Check out the repo
Run scripts/Test-VoiceCaptureProject.ps1
```

Recommended command:

```powershell
pwsh -NoProfile -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

The workflow should not call Ollama, access iCloud Drive, or process private note files.

### Step 5 — Review `.gitignore`

Ensure `.gitignore` protects local/private/generated files.

Expected entries should include the project-appropriate equivalent of:

```gitignore
config/voice-capture.config.ps1
logs/
*.log
cleaned/
archive-raw/
failed/
*.tmp
*.bak
```

Do not ignore source checkpoint docs, scripts, prompts, README, config example, or workflow files.

### Step 6 — Update README with the solo-owner workflow

Add a short section explaining the new low-cognitive-load workflow:

```text
Before commit:
Run .\scripts\Test-VoiceCaptureProject.ps1

After push:
Confirm GitHub Actions is green
```

Document that CI does not process private notes, require iCloud Drive, or require Ollama.

## 8. Validation

Run local validation from the repository root:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1"
```

Also test the CI-style command locally:

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
```

PowerShell syntax validation should be included inside the script. If additional focused validation is warranted, use only checkpoint-relevant validation.

Do not process real dictated notes during this checkpoint.

## 9. Acceptance Criteria

This checkpoint is complete when:

```text
docs/checkpoints/005-one-command-cicd-safety-check.md exists
scripts/Test-VoiceCaptureProject.ps1 exists
.github/workflows/ci.yml exists
README.md documents the one-command workflow
.gitignore protects local config, logs, and generated/private outputs
One local command validates the project
GitHub Actions runs the same validation script
Validation does not require iCloud Drive
Validation does not require Ollama
Validation does not process private notes
Validation catches PowerShell syntax errors
Validation catches tracked private/generated files
Claude Code reports changed files and validation results
No commit or push is performed unless explicitly authorized
```

## 10. Material Assumptions and Verification Needs

Assumptions to verify in the live repo:

```text
The repository root is C:\repo\claude\00-home\voice-capture-mvp
The project already follows the docs/checkpoints numbered convention
PowerShell 7 / pwsh is available locally
Git is initialized for the project or will be initialized before using GitHub Actions
The repository will be hosted on GitHub
The default branch is main
```

If the live repository uses a different default branch, adjust `.github/workflows/ci.yml` accordingly.

If `pwsh` is not available locally, the implementation may either document the requirement or adapt the validation command to Windows PowerShell. Prefer `pwsh` for consistency with the user’s Windows/PowerShell 7 environment.
