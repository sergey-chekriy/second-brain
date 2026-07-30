# User Guide

This repository is a local markdown second brain maintained by Codex.

## Mental Model

- `raw/` is source material you copy in. It is not the wiki.
- `wiki/` is the compiled knowledge base Codex creates and updates.
- `outputs/` is for reusable reports, briefs, memos, and review reports.
- Git and markdown are the source of truth.
- Obsidian can be used as a viewer/editor, but it is optional.

You do not need to manually structure wiki pages. Copy documents into `raw/inbox/`, then run the workflow script. `raw/inbox/` is only a drop zone; stable inbox sources live under `raw/inbox/processed/`.

## Daily Workflow

```bash
cp ~/Downloads/some-document.md raw/inbox/
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review   # only if needed
./scripts/brain.sh verify
./scripts/brain.sh commit "Ingest new sources"
```

`ingest` runs the writer pass and updates generated wiki pages, index, log, and manifest. `verify` runs a separate read-only reviewer pass. `fix-review` only runs when you explicitly ask for fixes.

Review the concise reviewer report before committing.

## Interactive Codex Mode

Shell/operator mode is when you run `./scripts/brain.sh` from your terminal. In that mode, `ingest`, `verify`, `fix-review`, `query`, and `synthesize` may launch Codex internally.

Interactive Codex mode is when you are already chatting with Codex in this repo. In that mode, avoid nested Codex commands:

```bash
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review
./scripts/brain.sh query "..."
./scripts/brain.sh synthesize "..."
```

Instead, ask Codex to run deterministic preparation and then use skills directly:

```bash
./scripts/brain.sh prepare-ingest
```

Then Codex should use `$wiki-ingest`, run `npm run check`, show status/diff, and use `$wiki-verify` directly without editing during verification. Do not commit automatically.

Safe commands inside interactive Codex:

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

## PDF Workflow

Copy PDFs into `raw/inbox/` like any other source:

```bash
cp ~/Downloads/architecture-report.pdf raw/inbox/
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh commit "Ingest architecture report"
```

During ingest, the script moves the PDF first, then creates a Markdown extraction wrapper:

```text
raw/inbox/architecture-report.pdf
-> raw/inbox/processed/architecture-report.pdf
-> raw/extracted/inbox/processed/architecture-report.pdf.md
-> wiki pages cite processed paths
```

The PDF remains the primary source. The `.pdf.md` file is a derived readable wrapper for Codex. Raw and extracted files are not auto-added by `./scripts/brain.sh commit` for privacy.

Manual commands:

```bash
./scripts/brain.sh process-inbox
./scripts/brain.sh extract-pdfs
```

PDF extraction uses Poppler's `pdftotext -layout`. On macOS:

```bash
brew install poppler
```

## Remove Source Workflow

Preview removal first:

```bash
./scripts/brain.sh remove-source --dry-run "architecture-report.pdf"
```

Then remove generated knowledge for that source:

```bash
./scripts/brain.sh remove-source "architecture-report.pdf"
```

This removes generated derivatives such as `.pdf.md` wrappers and moves dedicated summary pages to `wiki/_removed/`. It preserves the original raw source by default.

To reprocess after removal:

```bash
mv raw/inbox/processed/architecture-report.pdf raw/inbox/architecture-report.pdf
./scripts/brain.sh ingest
./scripts/brain.sh verify
```

If the source is already still in `raw/inbox/`, just run `./scripts/brain.sh ingest`.

## Query Workflow

```bash
./scripts/brain.sh query "What do we know about architecture decisions?"
./scripts/brain.sh query "What are the key principles of system design?"
./scripts/brain.sh synthesize "Create a source-backed architecture memo."
```

General questions search the whole second brain by default: index, concepts, summaries, projects, decisions, syntheses, then raw/extracted sources when needed. Scoped questions can name a source, topic, project, or folder.

Codex should not over-clarify when the query can be answered from all relevant sources. Query answers include a short `Sources used` section, preserve disagreements, and say when the answer is mostly based on one source or when the knowledge base has no relevant material.

Synthesis creates source-backed output and should preserve uncertainty.
