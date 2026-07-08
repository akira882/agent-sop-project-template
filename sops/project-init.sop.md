# Project Init

## Overview

This SOP bootstraps a repository that was created from this Agent-SOP project template and adapts it to a specific project. It detects (or confirms) the technology stack, then generates three stack-specific pieces of configuration: the CI workflow, the stack sections of CLAUDE.md, and the stack section of .gitignore. The stack-agnostic core of the template (SOPs, scripts, ADR conventions, slash commands) is never modified by this procedure. Use this SOP when a repository is first created from the template, or later when the project's stack changes and the stack-specific configuration must be regenerated.

## Parameters

- **project_name** (optional, default: repository directory name): Human-readable project name used for the CI workflow name, the `{{PROJECT_NAME}}` placeholder, and reporting.
- **project_summary** (optional, default: ask in the Step 2 confirmation prompt): One-line description of what this project is for. Written once into the `{{PROJECT_SUMMARY}}` placeholder of CLAUDE.md and AGENTS.md.
- **stack** (optional, default: auto-detect): Technology stack identifier. Must be one of: node-ts, python, go, rust, generic.
- **ci_level** (optional, default: standard): CI strictness level. minimal runs lint only; standard runs lint, test, and build.
- **mode** (optional, default: init): Execution mode. init is for first-time bootstrap; reconfigure is for changing the stack of an already-initialized repository.

**Constraints for parameter acquisition:**
- If all required parameters are already provided, You MUST proceed to the Steps
- If any required parameters are missing, You MUST ask for them before proceeding
- When asking for parameters, You MUST request all parameters in a single prompt
- When asking for parameters, You MUST use the exact parameter names as defined
- Because every parameter of this SOP is optional, You MUST state the effective value of each parameter (including applied defaults) in the Step 2 confirmation prompt, so the user confirms the defaults and not only the detection result

## Steps

### 1. Check Bootstrap State

Determine whether this repository has already been initialized by looking for the bootstrap marker file `.agents/bootstrap.json`. The marker records the stack, package manager, CI level, mode, and initialization timestamp of the previous run.

**Constraints:**
- You MUST check for the existence of `.agents/bootstrap.json` before making any change
- If `.agents/bootstrap.json` exists and mode is init, You MUST stop and ask the user whether to re-run with mode set to reconfigure, because re-initializing would overwrite configuration the user may have edited by hand after the first bootstrap
- If `.agents/bootstrap.json` does not exist and mode is reconfigure, You MUST treat the run as mode init and continue, since there is no prior state to reconfigure
- You MUST read the existing marker (when present) and keep its values available for comparison in later steps

### 2. Detect Project Stack

Identify the project stack from manifest files at the repository root, unless the stack parameter was explicitly provided. Detection mapping: `package.json` indicates node-ts; `pyproject.toml` or `requirements.txt` indicates python; `go.mod` indicates go; `Cargo.toml` indicates rust. Infer the package manager from lockfiles (for example: `package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`, `bun.lockb` for node-ts; `poetry.lock`, `uv.lock`, or plain pip for python; the toolchain-default manager for go and rust). If nothing matches, the candidate stack is generic.

**Constraints:**
- If the stack parameter was explicitly provided, You MUST skip detection and use the provided value
- You MUST present the detected stack, the inferred package manager, and the full list of files that will be created or modified (`.github/workflows/ci.yml`, CLAUDE.md marker sections, .gitignore marker section, a new ADR, `.agents/bootstrap.json`) in a single confirmation prompt
- If the `{{PROJECT_NAME}}` or `{{PROJECT_SUMMARY}}` placeholder is still present in CLAUDE.md and project_summary was not provided, You MUST ask for a one-line project summary in the same confirmation prompt, because an unfilled project description makes the repository's purpose unrecoverable from its documents weeks later
- You MUST NOT modify any file before the user confirms the detection result, because acting on a wrong stack guess would write incorrect configuration across multiple files that the user would then have to untangle
- If multiple stack manifests are detected, You MUST list all candidates in one prompt and ask the user to choose exactly one
- If no stack manifest is detected, You MUST propose generic and offer the full list of stack identifiers (node-ts, python, go, rust, generic) in one prompt
- You SHOULD record which manifest and lockfile files were found, as this evidence is written into the ADR in Step 6

### 3. Generate Stack CI Workflow

Copy the stack CI template `templates/stacks/<stack>/ci.yml` to `.github/workflows/ci.yml` and adapt it: set the workflow name to project_name, and if ci_level is minimal, remove the test and build steps so that only lint remains.

**Constraints:**
- You MUST copy from `templates/stacks/<stack>/ci.yml` rather than authoring a workflow from scratch
- You MUST set the workflow name to project_name
- If ci_level is minimal, You MUST remove the test and build steps and keep the lint step; for the generic stack, ci_level has no effect and You MUST keep the placeholder step as-is, because the generic template has no lint, test, or build steps to remove
- You MUST preserve the security posture of the template: `permissions: contents: read`, `persist-credentials: false`, and a concurrency group with cancel-in-progress
- For the generic stack or any stack not covered by a template, You MUST only use actions (with their pinned commit SHAs and version tag comments) that appear in the vetted-actions comment block inside `templates/stacks/generic/ci.yml`, and You MUST NOT introduce any other action or SHA, because unvetted actions and invented SHAs are a supply-chain risk that pinning is meant to prevent
- You MUST keep every action reference pinned to a full commit SHA with its version tag as a trailing comment

### 4. Fill CLAUDE.md Stack Sections

Transfer the stack-specific content from `templates/stacks/<stack>/claude-md.md` into CLAUDE.md. The template file has three headings — `## commands`, `## quality-gates`, `## conventions` — and CLAUDE.md has three matching marker sections of the form `<!-- STACK-CONFIG:BEGIN commands -->` ... `<!-- STACK-CONFIG:END commands -->` (and likewise for quality-gates and conventions). Copy the body under each template heading into the corresponding marker section, replacing any previous content between the markers, and substitute placeholder commands with the real commands of the package manager detected in Step 2.

**Constraints:**
- You MUST replace only the content between each pair of STACK-CONFIG markers and keep the marker lines themselves intact
- You MUST NOT modify any part of CLAUDE.md outside the marker sections, because the text outside the markers is stack-agnostic project policy that reconfiguration must never clobber. The single exception: if and only if the literal tokens `{{PROJECT_NAME}}` or `{{PROJECT_SUMMARY}}` are still present in CLAUDE.md or AGENTS.md, You MUST replace those tokens once with project_name and project_summary, and You MUST NOT touch those lines on any later run, because after the first replacement the line becomes human-maintained content
- You MUST replace placeholder commands with the concrete commands of the detected package manager
- Every command You write into CLAUDE.md MUST be executable as-is by copy-paste from the repository root, without editing or additional context
- If a marker section is missing or malformed, You MUST follow the Troubleshooting guidance to restore it before writing content

### 5. Update Ignore Rules

Insert the stack ignore rules from `templates/stacks/<stack>/gitignore.txt` into the marker section of `.gitignore` delimited by the lines `# STACK-CONFIG:BEGIN` and `# STACK-CONFIG:END`, replacing any previous stack rules in that section.

**Constraints:**
- You MUST write the stack rules only between the `# STACK-CONFIG:BEGIN` and `# STACK-CONFIG:END` marker lines and keep both marker lines intact
- You MUST NOT add a rule that already exists elsewhere in `.gitignore`, because duplicate rules accumulate over repeated reconfigurations and make the file misleading to maintain
- You MUST NOT delete or rewrite any existing rule outside the marker section, because rules outside the markers may protect user-specific or project-specific files unrelated to the stack
- When mode is reconfigure, You MUST replace the previous stack's rules inside the marker section rather than appending after them

### 6. Record Architecture Decision

Create an ADR documenting the initialization (or reconfiguration) decision. Determine the next four-digit ADR number from the existing files in `docs/adr/` (number 0001 is already used by the template-adoption meta decision), copy `templates/adr/template.md`, and fill it in Japanese.

**Constraints:**
- You MUST base the ADR on `templates/adr/template.md` and save it as `docs/adr/NNNN-kebab-title.md` with NNNN being the highest existing number plus one, zero-padded to four digits
- You MUST write the ADR body in Japanese, per the repository language policy
- You MUST record the detection evidence (the manifest and lockfile files found in Step 2) in the context section of the ADR
- You MUST state the chosen stack, package manager, and ci_level in the decision section
- When mode is reconfigure, You SHOULD reference the previous stack and the reason for the change in the context section

### 7. Verify Generated Configuration

Validate everything that was generated. Run the repository validation script `scripts/validate-all.sh`. If a workflow linter such as actionlint is available in the environment, run it against `.github/workflows/ci.yml`. If the repository already contains source files, run the lint command that was written into CLAUDE.md in Step 4 to prove it works.

**Constraints:**
- You MUST run `bash scripts/validate-all.sh` and treat any failure as blocking
- If a workflow linter is available, You SHOULD run it against `.github/workflows/ci.yml`; if it is not available, You MUST skip it and note the skip in the final report
- If the repository contains source files for the chosen stack, You SHOULD execute the lint command recorded in CLAUDE.md to confirm it runs from the repository root
- If any verification fails, You MUST fix the generated files and re-run the verification until it passes
- You MUST NOT disable, weaken, or delete a verification check to make it pass, because a green result obtained by removing the check hides real configuration defects from every future run

### 8. Write Bootstrap Marker and Commit

Record the bootstrap state and commit all changes. Write `.agents/bootstrap.json` with exactly these fields: template_version, stack, package_manager, ci_level, mode, initialized_at (ISO 8601 timestamp). Then create a single commit following Conventional Commits, for example `chore: initialize project for node-ts stack` (or `chore: reconfigure project for go stack` when mode is reconfigure).

**Constraints:**
- You MUST write `.agents/bootstrap.json` containing the fields template_version, stack, package_manager, ci_level, mode, and initialized_at in ISO 8601 format
- You MUST read template_version from the `VERSION` file at the repository root, and You MUST NOT invent or guess the value, because the marker must identify reproducibly which template release the repository was bootstrapped from
- You MUST create one commit that includes all files changed by this SOP, with a Conventional Commits message
- You MUST NOT push the commit to any remote repository, because publishing before human review defeats the review gate this template enforces
- You MUST finish by reporting, in Japanese, the list of changed files and exactly one recommended next action for the user

## Examples

### Example 1: First initialization of a Node.js repository

A repository created from this template contains `package.json` and `pnpm-lock.yaml`. The user runs project-init with no parameters.

1. `.agents/bootstrap.json` does not exist, so the run proceeds as init.
2. Detection finds `package.json` (stack node-ts) and `pnpm-lock.yaml` (package manager pnpm). The agent shows one prompt: detected stack node-ts, package manager pnpm, and the files to be changed (`.github/workflows/ci.yml`, CLAUDE.md marker sections, `.gitignore` marker section, `docs/adr/0002-...md`, `.agents/bootstrap.json`). The user confirms.
3. `templates/stacks/node-ts/ci.yml` is copied to `.github/workflows/ci.yml`; the workflow name becomes the project name; ci_level standard keeps lint, test, and build.
4. The commands, quality-gates, and conventions bodies from `templates/stacks/node-ts/claude-md.md` are transferred into the CLAUDE.md marker sections with pnpm commands.
5. Node ignore rules are placed inside the `.gitignore` marker section.
6. `docs/adr/0002-adopt-node-ts-stack.md` is written in Japanese, citing `package.json` and `pnpm-lock.yaml` as evidence.
7. `scripts/validate-all.sh` passes; the workflow linter passes.
8. `.agents/bootstrap.json` is written and the commit `chore: initialize project for node-ts stack` is created. The agent reports the changed files and one next action in Japanese.

### Example 2: Reconfiguring from python to go

A repository previously initialized for python is being rewritten in Go; `go.mod` now exists. The user runs project-init with mode=reconfigure.

1. `.agents/bootstrap.json` exists with stack python; mode is reconfigure, so the run continues.
2. Detection finds `go.mod`; the agent confirms the switch from python to go and the file list in one prompt.
3. `.github/workflows/ci.yml` is regenerated from `templates/stacks/go/ci.yml`.
4. The CLAUDE.md marker sections are replaced with the go template bodies; the marker lines and all text outside them are untouched.
5. Inside the `.gitignore` marker section, the python rules are replaced by go rules; rules outside the markers stay.
6. A new ADR records the stack change, citing `go.mod` and referencing the earlier python decision.
7. Verification passes.
8. `.agents/bootstrap.json` is updated (stack go, mode reconfigure, new initialized_at) and the commit `chore: reconfigure project for go stack` is created; no push is performed.

## Troubleshooting

### STACK-CONFIG markers are missing or corrupted

If CLAUDE.md or `.gitignore` no longer contains an intact marker pair, do not guess at boundaries, because a wrong guess would overwrite stack-agnostic user content outside the section. Restore the exact marker lines: for CLAUDE.md the three pairs `<!-- STACK-CONFIG:BEGIN commands -->` / `<!-- STACK-CONFIG:END commands -->`, `<!-- STACK-CONFIG:BEGIN quality-gates -->` / `<!-- STACK-CONFIG:END quality-gates -->`, and `<!-- STACK-CONFIG:BEGIN conventions -->` / `<!-- STACK-CONFIG:END conventions -->`; for `.gitignore` the single pair `# STACK-CONFIG:BEGIN` / `# STACK-CONFIG:END`. Re-apply any user content that was visibly outside the damaged section, then re-run the affected step. Report the repair to the user in the final summary.

### Multiple stack manifests detected

Repositories sometimes contain more than one manifest (for example `package.json` for tooling plus `pyproject.toml` for the main code). Never pick silently, because a wrong stack choice propagates incorrect configuration into CI, CLAUDE.md, and .gitignore at once: list every candidate with its evidence file in a single prompt and let the user choose one stack. Suggest generic if the user says the repository is genuinely polyglot.

### Workflow linter is not installed

If no workflow linter such as actionlint is available, skip that check, continue with the remaining verification, and explicitly tell the user in the final report that the workflow was not lint-checked and how they can run the check later.

### Verification keeps failing

If `scripts/validate-all.sh` or a lint run fails repeatedly, compare the generated files against their sources under `templates/stacks/<stack>/` — the most common cause is a placeholder command that was not substituted with the detected package manager. Fix the generated file, never the check, because weakening the check hides the defect from every future run.
