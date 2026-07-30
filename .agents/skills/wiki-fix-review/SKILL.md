---
name: wiki-fix-review
description: Fix reviewer findings in generated second-brain files only after explicit user request. Use for the optional fixer pass after wiki-verify reports issues; edit generated wiki, output, doc, script, or manifest files as needed, never raw sources.
---

# Wiki Fix Review Workflow

Fix only reviewer findings. Do not broaden the task.

## Rules

- Run only after the user explicitly asks to fix review findings.
- Never modify `raw/`.
- Edit only files needed for the findings under `wiki/`, `outputs/`, `docs/`, `scripts/`, or `.brain/manifest.json`.
- Preserve source-backed claims.
- Downgrade unsupported claims to assumptions, inferences, or open questions.
- Remove claims that cannot be supported and do not add value.
- Fix generated wiki links from stale `raw/inbox/<file>` paths to final `raw/inbox/processed/<file>` paths when the file exists there.
- Do not move or edit raw source files.
- Do not delete PDFs.
- Do not commit.

## Steps

1. Read the latest reviewer report from the conversation. If a saved report exists, read the newest `outputs/reviews/*-review.md`.
2. Inspect the current diff and confirm no planned edit touches `raw/`.
3. For each finding, read the changed generated file and its cited raw source files.
4. Fix only the reported issue:
   - add or repair provenance;
   - soften overstated wording;
   - label assumptions, inferences, opinions, contradictions, and open questions;
   - move preserved conflicts to `wiki/contradictions/` when appropriate;
   - merge obvious duplicate generated pages and update links.
5. Update `wiki/INDEX.md` and `wiki/log.md` when wiki pages changed.
6. Run `npm run check`.
7. Produce a concise change summary with remaining risks.
