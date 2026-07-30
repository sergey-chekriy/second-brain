# Review Workflow

Use a safe two-pass workflow for wiki updates.

## Passes

1. Writer pass: `$wiki-ingest` reads `raw/` and creates or updates generated wiki files.
2. Reviewer pass: `$wiki-verify` reviews the current git diff against related raw sources without editing.
3. Fixer pass: `$wiki-fix-review` edits generated files only when explicitly requested.
4. Human pass: you read the concise report and commit when satisfied.

## Reviewer Status

- `PASS`: no material issues.
- `REVIEW_REQUIRED`: non-blocking issues such as weak wording, missing links, or possible duplicates.
- `BLOCK`: raw files changed, broken provenance, unsupported critical claims, or dangerous/hallucinated technical claims.

Persistent review reports can be saved under `outputs/reviews/`, for example `outputs/reviews/2026-07-30-review.md`. By default, `./scripts/brain.sh verify` prints the report only.

For PDF ingests, the reviewer checks claims against readable `.pdf.md` wrappers under `raw/extracted/inbox/processed/` and confirms the original PDF is cited under `raw/inbox/processed/`. Empty or suspiciously short wrappers and stale `raw/inbox/<file>` links should be flagged.

## Commands

```bash
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review   # only after reviewing findings
./scripts/brain.sh verify
./scripts/brain.sh commit "Ingest new sources"
```

The commit helper intentionally does not auto-add `raw/`. Add public files under `raw/inbox/processed/` or `raw/extracted/` manually if you want them committed.

For removals, review that generated derivatives were removed, dedicated pages moved to `wiki/_removed/`, shared pages were not blindly deleted, and original raw sources were preserved.
