<#
.SYNOPSIS
Creates or updates a Desktop shortcut that launches Start-VoiceCapture.ps1.

.DESCRIPTION
Idempotent: running this script multiple times overwrites the same shortcut
file with the same target, so it is always safe to re-run.

Run:
pwsh -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Install-VoiceCaptureShortcut.ps1"
#>

[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$ScriptPath = $MyInvocation.MyCommand.Path
$ScriptDir = Split-Path -Parent $ScriptPath
$ProjectRoot = Split-Path -Parent $ScriptDir
$LauncherPath = Join-Path $ScriptDir "Start-VoiceCapture.ps1"

if (-not (Test-Path $LauncherPath)) {
    Write-Host "FAILURE: Launcher not found at $LauncherPath" -ForegroundColor Red
    exit 1
}

$pwshCommand = Get-Command pwsh -ErrorAction SilentlyContinue
if (-not $pwshCommand) {
    Write-Host "FAILURE: pwsh (PowerShell 7) not found on PATH. Install PowerShell 7 first." -ForegroundColor Red
    exit 1
}

$DesktopPath = [Environment]::GetFolderPath("Desktop")
$ShortcutPath = Join-Path $DesktopPath "Run Voice Capture.lnk"

$WScriptShell = New-Object -ComObject WScript.Shell
$Shortcut = $WScriptShell.CreateShortcut($ShortcutPath)
$Shortcut.TargetPath = $pwshCommand.Source
$Shortcut.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$LauncherPath`""
$Shortcut.WorkingDirectory = $ProjectRoot
$Shortcut.Description = "Run Voice Capture cleanup"
$Shortcut.Save()

Write-Host "Shortcut created/updated: $ShortcutPath"
Write-Host "Target: $($Shortcut.TargetPath) $($Shortcut.Arguments)"
exit 0
