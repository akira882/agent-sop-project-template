# CODEASSIST.md

Constraints for the code-assist SOP and any coding agent working in this repository:

- TDD required (RED-GREEN-REFACTOR): write a failing test first, make it pass, then refactor.
- Conventional Commits for all commit messages.
- MUST NOT `git push` (the owner publishes after review).
- Record architecture decisions in `docs/adr/` via the adr-new SOP.
- Use `.agents/scratchpad/` for temporary files; never commit its contents.
- Respect STACK-CONFIG markers in `CLAUDE.md` and `.gitignore`: only the project-init SOP rewrites the marked regions, and hand edits must stay outside them.
