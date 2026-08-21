<#
.SYNOPSIS
One-command validation baseline for the Voice Capture MVP (Checkpoint 005).

.DESCRIPTION
Checks that required project files exist, that PowerShell scripts under scripts\
parse without syntax errors, and that no private/generated files are tracked by git.

This script never processes voice notes, never requires iCloud Drive, and never
requires Ollama. It does not modify any files.

Run locally:
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1"

Run in CI:
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Test-VoiceCaptureProject.ps1" -CI
#>

[CmdletBinding()]
param(
    [switch]$CI
)

$ErrorActionPreference = "Stop"

$ScriptPath = $MyInvocation.MyCommand.Path
$ScriptDir = Split-Path -Parent $ScriptPath
$ProjectRoot = Split-Path -Parent $ScriptDir

$script:FailureCount = 0
$script:CheckCount = 0

function Write-CheckPass {
    param([string]$Message)
    $script:CheckCount++
    Write-Host "PASS: $Message" -ForegroundColor Green
}

function Write-CheckFail {
    param([string]$Message)
    $script:CheckCount++
    $script:FailureCount++
    Write-Host "FAIL: $Message" -ForegroundColor Red
}

function Test-RequiredFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$RelativePath
    )

    $fullPath = Join-Path $ProjectRoot $RelativePath
    if (Test-Path $fullPath -PathType Leaf) {
        Write-CheckPass "Required file exists: $RelativePath"
    }
    else {
        Write-CheckFail "Required file missing: $RelativePath"
    }
}

Write-Host "Voice Capture MVP - Project Validation"
Write-Host "ProjectRoot: $ProjectRoot"
Write-Host "Mode: $(if ($CI) { 'CI' } else { 'Local' })"
Write-Host ""

Write-Host "--- Required files ---"
Test-RequiredFile "README.md"
Test-RequiredFile ".gitignore"
Test-RequiredFile "scripts\Clean-VoiceNotes.ps1"
Test-RequiredFile "prompts\cleanup-prompt.md"
Test-RequiredFile "config\voice-capture.config.example.ps1"
Test-RequiredFile "docs\checkpoints\000-README.md"
Test-RequiredFile "docs\checkpoints\005-one-command-cicd-safety-check.md"

Write-Host ""
Write-Host "--- PowerShell syntax check ---"
$scriptsDir = Join-Path $ProjectRoot "scripts"
if (Test-Path $scriptsDir) {
    $ps1Files = Get-ChildItem -Path $scriptsDir -Filter "*.ps1" -File
    if ($ps1Files.Count -eq 0) {
        Write-CheckFail "No .ps1 files found under scripts\"
    }
    foreach ($file in $ps1Files) {
        $tokens = $null
        $parseErrors = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$parseErrors)

        if ($parseErrors.Count -eq 0) {
            Write-CheckPass "PowerShell syntax OK: scripts\$($file.Name)"
        }
        else {
            Write-CheckFail "PowerShell syntax error(s) in scripts\$($file.Name)"
            foreach ($parseError in $parseErrors) {
                Write-Host "    $($parseError.Message) at line $($parseError.Extent.StartLineNumber), col $($parseError.Extent.StartColumnNumber)" -ForegroundColor Red
            }
        }
    }
}
else {
    Write-CheckFail "scripts\ directory not found"
}

Write-Host ""
Write-Host "--- Git tracked-file safety check ---"

function Test-GitCommandAvailable {
    return $null -ne (Get-Command git -ErrorAction SilentlyContinue)
}

if (-not (Test-GitCommandAvailable)) {
    Write-CheckFail "git command not available - cannot verify tracked-file safety"
}
elseif (-not (Test-Path (Join-Path $ProjectRoot ".git"))) {
    Write-CheckFail "Not inside a git repository - cannot verify tracked-file safety"
}
else {
    Push-Location $ProjectRoot
    try {
        $trackedFiles = git ls-files
    }
    finally {
        Pop-Location
    }

    if ($trackedFiles -contains "config/voice-capture.config.ps1") {
        Write-CheckFail "config/voice-capture.config.ps1 is tracked by git (must stay local-only)"
    }
    else {
        Write-CheckPass "config/voice-capture.config.ps1 is not tracked by git"
    }

    $privatePatterns = @(
        '^cleaned/',
        '^archive-raw/',
        '^failed/',
        '(^|/)logs/.*\.log$',
        '\.tmp$',
        '\.bak$'
    )

    $offendingFiles = @()
    foreach ($trackedFile in $trackedFiles) {
        foreach ($pattern in $privatePatterns) {
            if ($trackedFile -match $pattern) {
                $offendingFiles += $trackedFile
                break
            }
        }
    }

    if ($offendingFiles.Count -eq 0) {
        Write-CheckPass "No private/generated files are tracked by git"
    }
    else {
        Write-CheckFail "Private/generated files are tracked by git:"
        foreach ($offendingFile in $offendingFiles) {
            Write-Host "    $offendingFile" -ForegroundColor Red
        }
    }
}

Write-Host ""
Write-Host "--- Summary ---"
Write-Host "Checks run: $script:CheckCount"
Write-Host "Failures: $script:FailureCount"

if ($script:FailureCount -gt 0) {
    Write-Host "RESULT: FAIL" -ForegroundColor Red
    exit 1
}
else {
    Write-Host "RESULT: PASS" -ForegroundColor Green
    exit 0
}
