# Checkpoints README

Project ID: `VOICE-CAPTURE-MVP`

## Purpose

This folder stores numbered implementation checkpoints for the iPhone-to-Windows voice capture MVP.

Use this split:

```text
ChatGPT Project chat
→ planning, architecture, prompt design, checkpoint design, decision records

Claude Code
→ repo edits, local script changes, command execution, testing, implementation handoffs
```

## Numbering convention

Use three-digit checkpoint numbers:

```text
000-README.md
001-mvp-file-drop-baseline.md
002-iphone-shortcut-save-file.md
003-windows-cleanup-script.md
004-claude-code-run-handoff.md
```

Add new checkpoints using the next number:

```text
005-<short-kebab-name>.md
006-<short-kebab-name>.md
```

## Output ID convention

Use a human-readable output ID at the top of important docs:

```text
Output ID: VOICE-CAPTURE-MVP-YYYYMMDD-O##
```

Example:

```text
Output ID: VOICE-CAPTURE-MVP-20260821-O01
```

## Checkpoint template

Each checkpoint should include:

```markdown
# 00X — Title

Output ID: VOICE-CAPTURE-MVP-YYYYMMDD-O##

## Goal

## Scope

## Inputs

## Steps

## Definition of Done

## Claude Code Handoff Prompt

## Verification

## Notes / Risks
```

## Definition of Done for this MVP

The initial MVP is successful when:

```text
3 dictated notes are saved from iPhone as .txt files
3 cleaned Markdown files are generated on Windows
3 raw files are archived
0 files are lost
No public endpoint is required
No new subscription is required
```
