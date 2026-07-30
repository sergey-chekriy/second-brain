# Agent Roles

## Interactive Codex Mode

When already inside a Codex session, use the role skills directly. Do not run `./scripts/brain.sh ingest`, `verify`, `fix-review`, `query`, or `synthesize`, because those commands may spawn nested Codex.

Safe commands inside interactive Codex are:

```bash
./scripts/brain.sh process-inbox
./scripts/brain.sh extract-pdfs
./scripts/brain.sh manifest
./scripts/brain.sh prepare-ingest
./scripts/brain.sh check
./scripts/brain.sh status
./scripts/brain.sh diff
./scripts/brain.sh remove-source --dry-run "file.pdf"
npm run check
npm run manifest
```

Use `$wiki-ingest`, `$wiki-verify`, `$wiki-fix-review`, `$wiki-query`, and `$wiki-synthesis` in the current session instead.

## Writer

Use `$wiki-ingest`.

- Read source files from `raw/`.
- Treat `raw/inbox/` as a drop zone and use final `raw/inbox/processed/` paths after `brain.sh ingest`.
- For PDFs, read derived wrappers under `raw/extracted/inbox/processed/` while citing the original processed PDF.
- Create or update generated wiki pages.
- Update `.brain/manifest.json`, `wiki/INDEX.md`, and `wiki/log.md`.
- Preserve uncertainty and contradictions.
- Never edit raw sources.

## Reviewer

Use `$wiki-verify`.

- Review the current git diff and related raw sources.
- Check whether wiki claims are source-backed.
- Flag unsupported claims, overstated technical claims, missing provenance, duplicate pages, broken links, bad index/log updates, and raw source edits.
- Flag stale links to temporary `raw/inbox/<file>` paths and PDF claims without matching processed `.pdf.md` wrappers.
- Do not edit files.

## Fixer

Use `$wiki-fix-review` only after explicit user request.

- Fix reviewer findings in generated files.
- Fix stale generated links to processed source paths when the processed files exist.
- Downgrade unsupported claims to assumptions, inferences, or open questions.
- Move contradictions to `wiki/contradictions/` when appropriate.
- Update index/log and run checks.
- Never edit raw sources.

## Remover

Use `$wiki-remove-source`.

- Preserve original raw sources by default.
- Remove generated derivatives for the target source.
- Move dedicated generated pages to `wiki/_removed/`.
- Do not delete shared pages blindly.
- Update manifest, index, and log.

## Query Agent

Use `$wiki-query`.

- Answer broad questions across the whole second brain by default.
- Do not ask which source to use unless the user explicitly scopes the question to a source, author, project, topic, or folder.
- Prefer wiki index, concepts, summaries, projects, decisions, and syntheses before raw/extracted sources.
- Include a short `Sources used` section.
- Preserve source disagreements and say when an answer is mostly based on one source.

## Human

- Read the reviewer report.
- Decide whether fixes are needed.
- Commit only after review.
- Add raw files manually when they are public and should be versioned.
- Raw and extracted files are not auto-added by the commit helper for privacy.
