# ADR New

## Overview

This SOP records a project decision as an Architecture Decision Record (ADR). It creates a new numbered ADR file under `docs/adr/`, based on `templates/adr/template.md` and written in Japanese, then commits it. Use this SOP immediately after a decision is made, or before performing an irreversible change, so that the reasoning is captured while the context is still fresh instead of being reconstructed from memory later.

## Parameters

- **title** (required): Short title of the decision. It is converted to kebab-case for the file name.
- **context** (optional): Background of the decision — the problem, the forces at play, and the alternatives considered. If omitted, it is drafted from the current conversation.
- **decision** (optional): The decision itself, stated as a full sentence. If omitted, it is drafted from the current conversation.
- **confidence** (optional, default: medium): Confidence level of the decision. One of: low, medium, high.

**Constraints for parameter acquisition:**
- If all required parameters are already provided, You MUST proceed to the Steps
- If any required parameters are missing, You MUST ask for them before proceeding
- When asking for parameters, You MUST request all parameters in a single prompt
- When asking for parameters, You MUST use the exact parameter names as defined

## Steps

### 1. Determine Next ADR Number

List the existing files in `docs/adr/` that match the `NNNN-kebab-title.md` pattern and compute the next number. Number 0001 is already used by the template's meta decision (adoption of the Agent-SOP template), so a fresh repository starts new decisions at 0002.

**Constraints:**
- You MUST take the highest existing NNNN and add one, then zero-pad the result to four digits
- You MUST NOT reuse or renumber an existing ADR number, because ADR numbers are stable identifiers that other documents and commits may already reference
- You MUST derive the file name as `docs/adr/NNNN-kebab-title.md`, converting the title to lowercase kebab-case ASCII
- If the title is not already ASCII (for example a Japanese title), You MUST propose a short English slug for the file name and confirm it during the Step 3 review, and You MUST NOT romanize the title, because romanized Japanese slugs are hard to read and search for both humans and tools

### 2. Draft ADR

Copy the structure of `templates/adr/template.md` and fill in every section in Japanese: context, the decision, the alternatives considered, the consequences, and the confidence level. Use the context and decision parameters when given; otherwise draft them from what was discussed in the current session.

**Constraints:**
- You MUST fill in every section of the template rather than leaving placeholders
- You MUST write the ADR body in Japanese, per the repository language policy
- You MUST make the ADR self-contained, and You MUST NOT reference local file paths, terminal output, or session state as the source of an explanation, because a reader who receives only the ADR (for example via a shared link or a different machine) cannot resolve such references
- You MUST record the confidence value (low, medium, or high) in the ADR
- You SHOULD state at least one alternative that was considered and why it was rejected

### 3. Review with User

Present the complete draft to the user for review before saving.

**Constraints:**
- You MUST present the full draft in a single prompt and ask for corrections or approval
- You MUST apply any requested corrections and re-present the draft until the user approves
- You MUST NOT save or commit the ADR before the user approves the draft, because an ADR is the durable record of the user's decision and must reflect their wording, not the agent's first guess

### 4. Save and Commit

Save the approved draft to `docs/adr/NNNN-kebab-title.md` and commit it.

**Constraints:**
- You MUST save the file at the path as finalized during the Step 3 review, recomputing the NNNN number from the current directory listing immediately before saving in case a concurrent change took the number
- You MUST create a commit whose message follows Conventional Commits with the `docs:` type, for example `docs: add ADR 0003 on database selection`
- You MUST NOT push the commit to any remote repository, because publishing before human review defeats the review gate this template enforces
- You MUST report the saved file path to the user in Japanese

## Examples

### Example: Recording a database choice

The user says: "PostgreSQLで行くことにしたのでADRにして" and provides title "PostgreSQLの採用".

1. `docs/adr/` contains 0001 and 0002, so the next number is 0003. Because the title is Japanese (non-ASCII), the English slug `adopt-postgresql` is proposed, making the path `docs/adr/0003-adopt-postgresql.md`, to be confirmed in the Step 3 review.
2. A Japanese draft is written from the template: context (the data model and the SQLite alternative considered), decision (PostgreSQLを採用する), consequences, and confidence medium.
3. The full draft is shown in one prompt; the user asks for one wording fix, which is applied and re-presented.
4. After approval, the file is saved and committed as `docs: add ADR 0003 on adopting PostgreSQL`. No push is performed; the file path is reported in Japanese.

## Troubleshooting

### docs/adr/ is empty or missing

If the directory does not exist or contains no numbered files, create the directory and start at 0002, because 0001 is reserved for the template-adoption meta decision defined by this template. If even 0001 is missing, restore it before proceeding by asking the user or re-creating it from `templates/adr/template.md`.

### Two ADRs would get the same number

If a concurrent change introduced a file with the number you computed, recompute the next number from the current directory listing just before saving, and update the file name and commit message accordingly.

### The title does not convert cleanly to kebab-case

If the title is entirely non-ASCII (for example pure Japanese), propose a short English slug for the file name in the review prompt of Step 3 and keep the original Japanese title inside the document heading.
