---
name: wiki-remove-source
description: Safely remove a previously ingested source from the active second-brain knowledge base while preserving original raw source files by default. Use for remove-source workflows that delete generated derivatives, move dedicated wiki pages to wiki/_removed, update manifest/index/log, and report manual review items.
---

# Wiki Remove Source Workflow

Use this workflow to remove source-backed knowledge safely.

## Rules

- Preserve original raw source files by default.
- Do not permanently delete raw files.
- Remove generated derivatives for the source, including PDF wrappers and legacy extracted text files.
- Move dedicated generated pages to `wiki/_removed/` instead of deleting them.
- Do not delete shared concept, project, decision, experiment, synthesis, QA, or scenario pages blindly.
- Update `wiki/INDEX.md`, `wiki/log.md`, and `.brain/manifest.json`.
- Run checks.

## Steps

1. Start with `./scripts/brain.sh remove-source --dry-run "<source>"`.
2. Confirm the matched source file is the intended one. If multiple raw files match, ask for an exact path.
3. Run `./scripts/brain.sh remove-source "<source>"` only when the user confirms or explicitly requests removal.
4. Verify generated derivatives were removed.
5. Verify dedicated summaries moved to `wiki/_removed/`.
6. Inspect manual-review pages and edit only clearly source-specific references if requested.
7. Run `npm run check`.
8. Produce a removal report listing preserved raw files, removed derivatives, moved pages, and manual-review items.
