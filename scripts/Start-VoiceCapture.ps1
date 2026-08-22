<#
.SYNOPSIS
One-click launcher for the Voice Capture MVP manual processing run.

.DESCRIPTION
Thin wrapper around scripts\Clean-VoiceNotes.ps1. It does not reimplement any
cleanup logic (finding inbox files, calling Ollama, writing Markdown, archiving
or failing raw files) -- it runs the existing cleanup script as a child process
and reports a clear success/failure result plus where to look next.

Run:
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Start-VoiceCapture.ps1"
#>

[CmdletBinding()]
param(
    [switch]$NoPause,
    [switch]$OpenCleanedFolder,
    [switch]$OpenLatestLog
)

$ErrorActionPreference = "Stop"

$ScriptPath = $MyInvocation.MyCommand.Path
$ScriptDir = Split-Path -Parent $ScriptPath
$CleanScriptPath = Join-Path $ScriptDir "Clean-VoiceNotes.ps1"

# Default output locations, matching Clean-VoiceNotes.ps1's built-in defaults.
# Clean-VoiceNotes.ps1 remains the source of truth for these paths; if
# config\voice-capture.config.ps1 overrides them, that script's own console
# output above shows the actual paths used for this run. Cleaned Markdown and
# logs stay local; raw archive/failed files stay inside iCloud Drive.
$DefaultOutputRoot = "C:\private\voice-capture"
$CleanedDir = Join-Path $DefaultOutputRoot "cleaned"
$LogsDir = Join-Path $DefaultOutputRoot "logs"
$ICloudRoot = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows"
$ArchiveDir = Join-Path $ICloudRoot "Voice Archive"
$FailedDir = Join-Path $ICloudRoot "Voice Failed"

function Complete-Launcher {
    param([int]$Code)

    if (-not $NoPause) {
        Write-Host ""
        Read-Host "Press Enter to close"
    }
    exit $Code
}

Write-Host "=================================================="
Write-Host " Voice Capture - Run Cleanup"
Write-Host "=================================================="
Write-Host ""

if (-not (Test-Path $CleanScriptPath)) {
    Write-Host "RESULT: FAILURE - Clean-VoiceNotes.ps1 not found at $CleanScriptPath" -ForegroundColor Red
    Complete-Launcher -Code 1
}

$pwshCommand = Get-Command pwsh -ErrorAction SilentlyContinue
if (-not $pwshCommand) {
    Write-Host "RESULT: FAILURE - pwsh (PowerShell 7) not found on PATH." -ForegroundColor Red
    Complete-Launcher -Code 1
}

Write-Host "Running: $CleanScriptPath"
Write-Host ""

& $pwshCommand.Source -NoProfile -ExecutionPolicy Bypass -File $CleanScriptPath
$exitCode = $LASTEXITCODE

Write-Host ""
if ($exitCode -eq 0) {
    Write-Host "RESULT: SUCCESS (exit code 0)" -ForegroundColor Green
}
else {
    Write-Host "RESULT: FAILURE (exit code $exitCode)" -ForegroundColor Red
}

Write-Host ""
Write-Host "Look here for results:"
Write-Host "  Cleaned:  $CleanedDir"
Write-Host "  Archived: $ArchiveDir"
Write-Host "  Failed:   $FailedDir"
Write-Host "  Logs:     $LogsDir"

if ($OpenCleanedFolder -and (Test-Path $CleanedDir)) {
    Invoke-Item $CleanedDir
}

if ($OpenLatestLog) {
    $latestLog = Get-ChildItem -Path $LogsDir -Filter "*.log" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1

    if ($latestLog) {
        Invoke-Item $latestLog.FullName
    }
    else {
        Write-Host "No log file found yet in $LogsDir"
    }
}

Complete-Launcher -Code $exitCode
