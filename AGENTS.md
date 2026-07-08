# Project Agents Guide

## Project Overview

**{{PROJECT_NAME}}** — {{PROJECT_SUMMARY}}
<!-- The {{...}} placeholders on the line above are replaced exactly once by /project-init. After that, humans may edit the line freely. -->

## .agents/ Layout

- `.agents/summary/` — session summaries. Committed; serves as handoff memory between sessions.
- `.agents/planning/` — plans and design notes. Committed; preserves decision context.
- `.agents/scratchpad/` — temporary working files. Never committed (gitignored).
- `.agents/bootstrap.json` — initialization marker written by the project-init SOP (template_version, stack, package_manager, ci_level, mode, initialized_at).

## SOPs Available

| SOP | Purpose | Command |
|---|---|---|
| `sops/project-init.sop.md` | Detect the stack and generate/reconfigure CLAUDE.md, .gitignore, and CI | `/project-init` |
| `sops/adr-new.sop.md` | Record an architecture decision in `docs/adr/` | `/adr-new` |
| `sops/session-close.sop.md` | Summarize the session into `.agents/summary/` | `/session-close` |

Agents MUST NOT run `git push`; the human owner publishes. Follow Conventional Commits.

<!-- CUSTOM INSTRUCTIONS BEGIN -->
## Custom Instructions
(Human-maintained notes for agents go here. Tools that regenerate AGENTS.md, such as the upstream codebase-summary SOP, must preserve this marker section.)
<!-- CUSTOM INSTRUCTIONS END -->
