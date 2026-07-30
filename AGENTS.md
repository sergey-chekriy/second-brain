# Codex Second Brain Agent

You maintain this repository as a local, source-backed markdown knowledge base.

## Core architecture

- `raw/` contains immutable source material copied by the user.
- `wiki/` contains structured markdown generated and maintained by Codex.
- `outputs/` contains reusable deliverables generated from the wiki/sources.
- `.brain/manifest.json` tracks raw source hashes and ingest status.
- `.agents/skills/` contains repo-specific Codex workflows.

## Non-negotiable rules

- Never edit files under `raw/` unless the user explicitly asks.
- Never delete raw files.
- Do not treat generated wiki text as authoritative without checking linked sources when accuracy matters.
- Every factual claim in `wiki/` must be traceable to source files via frontmatter or inline source notes.
- Preserve uncertainty and contradictions. Do not smooth over conflicts.
- Prefer updating existing pages over creating near-duplicates.
- Add or update `wiki/log.md` after every ingest, correction, synthesis, or structural change.
- Rebuild `wiki/INDEX.md` after adding, renaming, or materially changing wiki pages.
- Run `npm run check` after changing `wiki/`, `.brain/manifest.json`, or `tools/`.
- Before large edits, state the intended file changes. After edits, summarize the diff and unresolved issues.

## Multi-pass workflow

Default workflow:

1. Ingest/update generated wiki.
2. Verify current git diff with skeptical reviewer.
3. Fix only when explicitly requested.
4. Commit only after human review.

Reviewer mode is read-only. It must not edit files.

Fixer mode may edit generated files but must never edit raw sources.

Remove-source workflow preserves original raw sources by default. It may remove generated derivatives and move dedicated generated wiki pages to `wiki/_removed/`.

## Interactive Codex Mode

There are two ways to operate this repo.

Shell/operator mode means the user is running commands directly from a terminal. In that mode this is normal:

```bash
cp ~/Downloads/file.pdf raw/inbox/
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh commit "Ingest new source"
```

`brain.sh ingest`, `verify`, `fix-review`, `query`, and `synthesize` may launch Codex internally in shell/operator mode.

Interactive Codex mode means the user is already talking to Codex inside this repo. In that mode, do not run commands that spawn nested Codex:

```bash
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review
./scripts/brain.sh query "..."
./scripts/brain.sh synthesize "..."
```

Instead, run deterministic preparation directly, then use the matching skill in the current session:

```bash
./scripts/brain.sh prepare-ingest
```

Then use `$wiki-ingest` to update wiki pages, `wiki/INDEX.md`, `wiki/log.md`, and `.brain/manifest.json`. After ingest, run:

```bash
npm run check
git status --short
git diff --stat
```

Then use `$wiki-verify` directly in the current session to review the current git diff. Reviewer mode remains read-only. Do not commit automatically.

Safe commands inside interactive Codex because they do not spawn Codex:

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

## Source discipline

Use one of these source markers on generated pages:

```yaml
source_files:
  - raw/path/to/source.md
```

or, for cross-source pages:

```yaml
sources:
  - wiki/summaries/source-page.md
  - raw/path/to/source.md
```

When a statement is interpretive rather than directly stated by a source, mark it as an inference.

## Generated page frontmatter

Use this minimal structure where applicable:

```yaml
---
type: summary|concept|entity|project|decision|experiment|synthesis|scenario|qa|contradiction
title: Human Readable Title
status: active|draft|stale|archived
created: YYYY-MM-DD
updated: YYYY-MM-DD
source_files:
  - raw/example.md
sources:
  - wiki/summaries/example.md
confidence: high|medium|low
---
```

Keep frontmatter simple. Do not invent complex schemas unless the repository has a repeated need.

## Workflow selection

Use repo skills when possible:

- `$wiki-ingest` for adding new raw sources to the wiki.
- `$wiki-verify` for skeptical read-only review of the current git diff against raw sources.
- `$wiki-fix-review` for fixing reviewer findings after explicit user request.
- `$wiki-remove-source` for removing a previously ingested source from the active knowledge base while preserving raw files.
- `$wiki-query` for answering broad, scoped, or comparative questions from the whole knowledge base by default.
- `$wiki-lint` for fixing quality, link, index, source, and manifest problems.
- `$wiki-synthesis` for creating cross-source analysis, memos, or reports.

## Style

- Write concise, source-backed markdown.
- Use clear headings and short paragraphs.
- Use ordinary readable code and simple scripts.
- Avoid unnecessary dependencies.
- Do not create a vector database or external service unless the user explicitly asks.
