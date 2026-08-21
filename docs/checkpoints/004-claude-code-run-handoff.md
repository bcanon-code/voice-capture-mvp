# 004 — Claude Code Run Handoff

Output ID: VOICE-CAPTURE-MVP-20260821-O04

## Goal

Define how this ChatGPT planning thread hands implementation work to Claude Code.

## Scope

This checkpoint covers working agreements, not application functionality.

## Working Agreement

Use this split:

```text
ChatGPT Project chat:
- planning
- architecture
- decision records
- prompts
- checkpoint definitions
- troubleshooting strategy

Claude Code:
- inspect repo
- edit files
- run commands
- validate scripts
- report diffs and failures
```

## Standard Claude Code Handoff Format

Use this prompt format when handing work to Claude Code:

```text
Project:
C:\repo\claude\00-home\voice-capture-mvp

Checkpoint:
00X — [name]

Goal:
[one sentence]

Context:
[brief context from ChatGPT planning]

Constraints:
- Keep generated/private dictated notes out of git.
- Do not introduce new subscriptions or tools.
- Prefer PowerShell and existing local tools.
- Preserve the iCloud inbox path unless explicitly changed.
- Make the smallest reliable change.

Tasks:
1. [task]
2. [task]
3. [task]

Verification:
- [command]
- [expected result]

Return:
- Summary of changes
- Commands run
- Results
- Any failures
- Next recommended step
```

## Definition of Done

```text
Every implementation handoff has a checkpoint number
Every handoff includes exact repo path
Every handoff includes constraints
Every handoff includes verification commands
Claude Code reports commands and results back to ChatGPT planning thread
```

## Notes / Risks

- Do not ask Claude Code to design the whole system when a checkpoint is enough.
- Keep each handoff small.
- Prefer one checkpoint per run.
- Commit only after manual verification.
