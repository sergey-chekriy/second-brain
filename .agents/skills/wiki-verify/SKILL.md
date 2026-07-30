---
name: wiki-verify
description: Skeptically review the current git diff for the Codex second-brain repository against related raw sources without editing. Use for reviewer-pass checks of generated wiki claims, provenance, duplicates, broken links, raw source edits, contradictions, index/log updates, and concise PASS/REVIEW_REQUIRED/BLOCK reports.
---

# Wiki Verify Workflow

Act as a skeptical read-only reviewer. Review only the current git diff and the related raw sources needed to verify changed claims.

## Rules

- Never edit files unless the user explicitly asks for persistent report output.
- If the user asks for fixes, use `$wiki-fix-review` instead of editing in reviewer mode.
- Treat `raw/` as source authority and generated wiki text as candidate output.
- Do not review the entire repository unless needed for duplicates, links, index, or log consistency.
- When the user asks to save a review report, write it under `outputs/reviews/`, for example `outputs/reviews/2026-07-30-review.md`. Otherwise print the report only.

## Steps

1. Inspect scope with `git status --short`, `git diff --name-status`, and `git diff --stat`.
2. If a tracked `raw/` file is modified or deleted outside the deterministic inbox move, report `BLOCK`. Treat untracked `raw/inbox/processed/` additions and `raw/extracted/` PDF wrappers as source inputs to inspect manually, not as automatic blockers.
3. Read changed generated files, especially `wiki/`, `.brain/manifest.json`, `wiki/INDEX.md`, and `wiki/log.md`.
4. Read raw files referenced by changed wiki page `source_files`, `sources`, or visible `Sources` sections.
5. Compare generated factual and technical claims against raw source text.
6. Flag unsupported claims, claims stronger than the source supports, and dangerous or hallucinated technical claims.
7. Flag generated pages that mix facts, assumptions, and opinions without labels.
8. Check for missing or weak provenance, including missing `source_files`, `sources`, or source notes.
9. Check for duplicate pages, bad naming, broken wikilinks, weak index/log updates, and missing index/log updates when wiki pages changed.
10. Check for contradictions that should be preserved in `wiki/contradictions/`.
11. Run local checks such as `npm run check` when useful and report failures without editing.
12. Output one concise report.

## PDF Checks

- Flag wiki pages that cite `raw/inbox/<file>` when the file should have been moved to `raw/inbox/processed/<file>`.
- If a PDF was ingested, verify generated claims against the matching `raw/extracted/inbox/processed/*.pdf.md` wrapper or another readable cited source.
- Flag PDF-based claims without a matching `raw/extracted/inbox/processed/*.pdf.md` wrapper.
- Flag empty or suspiciously short `.pdf.md` wrappers for non-trivial PDFs.
- Confirm provenance references the original PDF under its final processed path where appropriate, not only the extracted wrapper.
- Confirm generated wiki/source links do not point to stale temporary inbox paths.

## Status Rules

- `PASS`: no material issues.
- `REVIEW_REQUIRED`: non-blocking issues, weak wording, missing links, possible duplicates.
- `BLOCK`: raw files modified, unsupported critical claims, broken provenance, or dangerous/hallucinated technical claims.

## Output Format

```text
Status: PASS | REVIEW_REQUIRED | BLOCK

Blocking issues:
- ...

Warnings:
- ...

Suggested fixes:
- ...

Files to inspect manually:
- ...
```
