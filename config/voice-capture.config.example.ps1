# Voice Capture MVP local config
# Copy this file to:
# C:\repo\claude\00-home\voice-capture-mvp\config\voice-capture.config.ps1
#
# Then edit values if needed.
#
# Do not commit voice-capture.config.ps1 if it contains private local paths.

# Folder where the iPhone Shortcut saves raw .txt files.
$ICloudInbox = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Inbox"

# Folders inside iCloud Drive where successfully processed and failed raw
# .txt files are moved. Keeping raw files inside iCloud Drive (instead of
# moving them to a local folder) avoids the "this file will no longer be
# available in iCloud Drive" move prompt during one-click processing.
$ICloudArchive = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Archive"
$ICloudFailed = "C:\Users\bcano\iCloudDrive\iCloud~is~workflow~my~workflows\Voice Failed"

# Private output root. Cleaned Markdown and logs should stay outside the repo.
$OutputRoot = "C:\private\voice-capture"

# Ollama model to use.
$Model = "qwen2.5:7b"

# Path to reusable cleanup prompt.
$PromptPath = "C:\repo\claude\00-home\voice-capture-mvp\prompts\cleanup-prompt.md"
