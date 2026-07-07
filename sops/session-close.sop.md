# Session Close

## Overview

This SOP closes a working session in an orderly way. It collects what changed during the session from version control, writes a Japanese session summary document, checks whether any decisions made during the session are still undocumented as ADRs, and finally commits the session's work. Use it at the end of every working session so that project state is handed over through documents rather than through anyone's memory — the next session (or the next person) should be able to continue from the summary alone.

## Parameters

- **summary_dir** (optional, default: .agents/summary): Directory where the session summary document is written.
- **skip_commit** (optional, default: false): If true, the final commit step is skipped and changes are left staged or unstaged as they are.

**Constraints for parameter acquisition:**
- If all required parameters are already provided, You MUST proceed to the Steps
- If any required parameters are missing, You MUST ask for them before proceeding
- When asking for parameters, You MUST request all parameters in a single prompt
- When asking for parameters, You MUST use the exact parameter names as defined
- Because every parameter of this SOP is optional, You MUST state the effective value of each parameter (including applied defaults) when reporting at the end, so the user can see which defaults were used

## Steps

### 1. Collect Session Changes

Gather an accurate picture of what changed during the session from version control: the working-tree status, the diff of uncommitted changes, and the commits made since the session started. To determine where the session started, use the date of the newest existing summary file in `<summary_dir>` as the anchor and collect commits newer than it; if no summary file exists, collect the commits made today.

**Constraints:**
- You MUST inspect the working-tree status, the pending diff, and the recent commit history before writing anything
- You MUST use read-only inspection in this step, and You MUST NOT stage, commit, discard, or otherwise mutate any change while collecting, because the summary must describe the session as it actually is, and a mutation here could destroy uncommitted work before it is recorded
- You SHOULD note changes that version control cannot see (for example decisions discussed but not yet reflected in files) from the session conversation

### 2. Write Session Summary

Write a session summary to `<summary_dir>/YYYY-MM-DD-<topic>.md`, where the date is today and the topic is a short kebab-case slug of the session's main subject. The summary is written in Japanese and covers four things: what was done, which files changed, what was decided, and the single next action.

**Constraints:**
- You MUST write the summary in Japanese and include these four sections: やったこと (what was done), 変わったファイル (files changed), 決定事項 (decisions made), 次の1アクション (the one next action)
- You MUST name the file `YYYY-MM-DD-<topic>.md` inside summary_dir, creating the directory if it does not exist
- You MUST limit 次の1アクション to exactly one concrete action, because a handover with many next actions gives the next session no clear starting point
- You MUST make the summary self-contained, and You MUST NOT rely on references to terminal output, chat history, or machine-local paths to carry meaning, because a future reader has none of that context
- If a summary file for the same date and topic already exists, You MUST pick a distinct topic slug rather than overwriting it, because overwriting would erase the record of an earlier session

### 3. Check Undocumented Decisions

Compare the decisions identified in Steps 1 and 2 against the ADRs in `docs/adr/`. Architecture or policy decisions that were made during the session but have no ADR are candidates for documentation.

**Constraints:**
- You MUST list every architecture or policy decision from this session that is not recorded in `docs/adr/`
- If there is at least one undocumented decision, You MUST present the full list in a single prompt and ask the user which ones to record
- For each decision the user wants recorded, You SHOULD use the adr-new SOP to create the record
- If the user declines to record a decision, You MUST still keep it listed under 決定事項 in the session summary so it is not lost entirely
- You MUST NOT silently skip this check even when no decision seems obvious, because the point of the check is to catch decisions that did not feel like decisions at the time

### 4. Commit

Unless skip_commit is true, commit the session's remaining changes, including the summary document, with a Conventional Commits message such as `chore: close session 2026-07-07 project-init-sops`.

**Constraints:**
- If skip_commit is true, You MUST leave all changes uncommitted and only report the summary location
- If skip_commit is false, You MUST create a commit that includes the session summary and the session's remaining file changes, with a `chore:` Conventional Commits message
- You MUST NOT push the commit to any remote repository, because publishing before human review defeats the review gate this template enforces
- You MUST finish by reporting, in Japanese, the path of the session summary and whether a commit was created

## Examples

### Example: Closing a session after writing SOPs

A session produced three new SOP files and one design decision about validation strictness. The user runs session-close with defaults.

1. Inspection shows three untracked files under `sops/` and no commits since the session started; the conversation also contains the validation-strictness decision.
2. `.agents/summary/2026-07-07-sop-authoring.md` is written in Japanese with the four sections; 次の1アクション is "validate-all.sh をCIに組み込む".
3. The validation-strictness decision has no ADR, so it is presented in one prompt; the user chooses to record it, and the adr-new SOP is used to create `docs/adr/0002-...md`.
4. Everything is committed as `chore: close session 2026-07-07 sop-authoring`; no push is performed; the summary path is reported in Japanese.

### Example: Closing without committing

The user wants to review the diff manually and runs session-close with skip_commit=true.

1. Changes are collected read-only.
2. The summary is written to `.agents/summary/2026-07-07-refactor-review.md`.
3. No undocumented decisions are found, so the check reports nothing to record.
4. Because skip_commit is true, no commit is made; the agent reports, in Japanese, the summary path and that all changes remain uncommitted for manual review.

## Troubleshooting

### There are no changes at all

If version control shows a completely clean tree and no session commits, still write the summary — record what was investigated or discussed and the next action. A session with no file changes still produces knowledge worth handing over.

### summary_dir does not exist or is not writable

Create the directory if it is missing. If it cannot be created (for example due to permissions), ask the user for an alternative summary_dir in a single prompt instead of writing the summary to an ad-hoc location.

### The session mixed unrelated work streams

If the diff contains clearly unrelated groups of changes, say so in the summary's やったこと section and, if committing, prefer one commit per coherent group with the last commit closing the session. Do not force unrelated changes into a single commit, because a commit message that only describes part of its contents misleads future readers of the history.

### An undocumented decision is discovered after the commit

Run the adr-new SOP to record it as a new ADR in a follow-up commit. Do not amend or rewrite the session-close commit, since rewriting history that a reviewer may already be reading causes confusion.
