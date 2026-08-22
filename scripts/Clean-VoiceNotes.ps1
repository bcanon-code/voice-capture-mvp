<#
.SYNOPSIS
Cleans raw iPhone dictation .txt files into Markdown using a local Ollama model.

.DESCRIPTION
This script processes raw .txt files saved by an iPhone Shortcut into an iCloud Drive folder.
It sends each note to a local Ollama model, writes a cleaned Markdown file, archives the raw file,
and logs the result.

MVP workflow:
iPhone Apple Dictation -> iCloud Drive Voice Inbox -> this script -> Ollama -> Markdown output.

Run:
powershell -ExecutionPolicy Bypass -File "C:\repo\claude\00-home\voice-capture-mvp\scripts\Clean-VoiceNotes.ps1"
#>

[CmdletBinding()]
param(
    [switch]$WhatIfMode
)

$ErrorActionPreference = "Stop"

# Resolve project paths.
$ScriptPath = $MyInvocation.MyCommand.Path
$ScriptDir = Split-Path -Parent $ScriptPath
$ProjectRoot = Split-Path -Parent $ScriptDir
$DefaultConfigPath = Join-Path $ProjectRoot "config\voice-capture.config.ps1"
$ExampleConfigPath = Join-Path $ProjectRoot "config\voice-capture.config.example.ps1"
$DefaultPromptPath = Join-Path $ProjectRoot "prompts\cleanup-prompt.md"

# Defaults. These can be overridden by config\voice-capture.config.ps1.
$ICloudInbox = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox"
$ICloudArchive = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive"
$ICloudFailed = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed"
$OutputRoot = "C:\private\voice-capture"
$Model = "qwen2.5:7b"
$PromptPath = $DefaultPromptPath

# Load local config if present.
if (Test-Path $DefaultConfigPath) {
    . $DefaultConfigPath
}

# Raw .txt files stay inside iCloud Drive (archive/failed) so moving them never
# triggers the "this file will no longer be available in iCloud Drive" popup.
# Only cleaned Markdown and logs live under the local OutputRoot.
$CleanedDir = Join-Path $OutputRoot "cleaned"
$LogsDir = Join-Path $OutputRoot "logs"

New-Item -ItemType Directory -Path $CleanedDir, $LogsDir, $ICloudArchive, $ICloudFailed -Force | Out-Null

$LogFile = Join-Path $LogsDir ("voice-capture-" + (Get-Date -Format "yyyy-MM-dd") + ".log")

function Write-Log {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message
    )

    $line = "$(Get-Date -Format "yyyy-MM-dd HH:mm:ss") $Message"
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    Write-Host $line
}

function Test-CommandAvailable {
    param(
        [Parameter(Mandatory = $true)]
        [string]$CommandName
    )

    return $null -ne (Get-Command $CommandName -ErrorAction SilentlyContinue)
}

function Get-SafeOutputFileName {
    param(
        [Parameter(Mandatory = $true)]
        [string]$InputFileName
    )

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($InputFileName)
    $safeBaseName = $baseName -replace '[^\w\-.]+', '-'
    return "$safeBaseName.md"
}

function Invoke-OllamaCleanup {
    param(
        [Parameter(Mandatory = $true)]
        [string]$PromptText,

        [Parameter(Mandatory = $true)]
        [string]$RawText,

        [Parameter(Mandatory = $true)]
        [string]$ModelName
    )

    $fullPrompt = @"
$PromptText

Dictated note:

$RawText
"@

    # Pipe prompt to Ollama and capture output.
    $output = $fullPrompt | ollama run $ModelName

    if ([string]::IsNullOrWhiteSpace(($output | Out-String))) {
        throw "Ollama returned empty output."
    }

    return ($output | Out-String).Trim()
}

Write-Log "START Voice Capture cleanup"
Write-Log "ProjectRoot: $ProjectRoot"
Write-Log "ICloudInbox: $ICloudInbox"
Write-Log "ICloudArchive: $ICloudArchive"
Write-Log "ICloudFailed: $ICloudFailed"
Write-Log "OutputRoot: $OutputRoot"
Write-Log "Model: $Model"
Write-Log "PromptPath: $PromptPath"

if (-not (Test-Path $ICloudInbox)) {
    Write-Log "ERROR: iCloud inbox not found: $ICloudInbox"
    Write-Log "TIP: Confirm Windows iCloud Drive sync path, then update config\voice-capture.config.ps1."
    exit 1
}

if (-not (Test-Path $PromptPath)) {
    Write-Log "ERROR: Prompt file not found: $PromptPath"
    exit 1
}

if (-not (Test-CommandAvailable -CommandName "ollama")) {
    Write-Log "ERROR: Ollama command not found. Install Ollama or open a new PowerShell window."
    exit 1
}

$PromptText = Get-Content -Path $PromptPath -Raw -Encoding UTF8

# Only process stable-looking files. iCloud may be syncing; wait briefly if files are very new.
$now = Get-Date
$files = Get-ChildItem -Path $ICloudInbox -Filter "*.txt" -File |
    Where-Object { ($now - $_.LastWriteTime).TotalSeconds -ge 5 } |
    Sort-Object LastWriteTime

if ($files.Count -eq 0) {
    Write-Log "No new stable .txt voice notes found."
    Write-Log "SUMMARY: Found=0 Processed=0 Archived=0 Failed=0 Skipped=0"
    Write-Log "END Voice Capture cleanup"
    exit 0
}

Write-Log "Found $($files.Count) file(s)."

$ProcessedCount = 0
$ArchivedCount = 0
$FailedCount = 0
$SkippedCount = 0

foreach ($file in $files) {
    try {
        Write-Log "Processing: $($file.FullName)"

        $rawText = Get-Content -Path $file.FullName -Raw -Encoding UTF8

        if ([string]::IsNullOrWhiteSpace($rawText)) {
            throw "Raw file is empty."
        }

        $outputFileName = Get-SafeOutputFileName -InputFileName $file.Name
        $outputPath = Join-Path $CleanedDir $outputFileName
        $archivePath = Join-Path $ICloudArchive $file.Name

        if ($WhatIfMode) {
            Write-Log "SKIPPED (WhatIf): Would clean $($file.Name) to $outputPath and archive raw file."
            $SkippedCount++
            continue
        }

        # Never silently overwrite existing cleaned output from a prior run.
        if (Test-Path $outputPath) {
            $outputBase = [System.IO.Path]::GetFileNameWithoutExtension($outputFileName)
            $outputPath = Join-Path $CleanedDir ("$outputBase--rerun-" + (Get-Date -Format "yyyyMMdd-HHmmss") + ".md")
            Write-Log "NOTICE: Cleaned output already exists for $($file.Name); writing rerun copy $outputPath"
        }

        $cleanedText = Invoke-OllamaCleanup -PromptText $PromptText -RawText $rawText -ModelName $Model

        $markdown = @"
# Voice Note

Created: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Source File: $($file.Name)
Status: Cleaned
Model: $Model

$cleanedText
"@

        Set-Content -Path $outputPath -Value $markdown -Encoding UTF8
        Write-Log "SUCCESS: Created $outputPath"
        $ProcessedCount++

        # Move raw file to archive. If a same-name archive exists, append timestamp.
        if (Test-Path $archivePath) {
            $archiveBase = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
            $archiveExt = [System.IO.Path]::GetExtension($file.Name)
            $archivePath = Join-Path $ICloudArchive ("$archiveBase--archived-" + (Get-Date -Format "yyyyMMdd-HHmmss") + "$archiveExt")
        }

        Move-Item -Path $file.FullName -Destination $archivePath -Force

        Write-Log "ARCHIVED: $archivePath"
        $ArchivedCount++
    }
    catch {
        Write-Log "FAILED: $($file.Name) - $($_.Exception.Message)"
        $FailedCount++

        try {
            $failedPath = Join-Path $ICloudFailed $file.Name
            if (Test-Path $failedPath) {
                $failedBase = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
                $failedExt = [System.IO.Path]::GetExtension($file.Name)
                $failedPath = Join-Path $ICloudFailed ("$failedBase--failed-" + (Get-Date -Format "yyyyMMdd-HHmmss") + "$failedExt")
            }

            Move-Item -Path $file.FullName -Destination $failedPath -Force
            Write-Log "MOVED TO FAILED: $failedPath"
        }
        catch {
            Write-Log "ERROR: Could not move failed file $($file.Name): $($_.Exception.Message)"
        }
    }
}

Write-Log "SUMMARY: Found=$($files.Count) Processed=$ProcessedCount Archived=$ArchivedCount Failed=$FailedCount Skipped=$SkippedCount"
Write-Log "END Voice Capture cleanup"
