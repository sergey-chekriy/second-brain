---
name: wiki-ingest
description: Ingest new or stale files from raw/ into the generated wiki. Use when asked to process inbox files, compile source documents into the second brain, update summaries, update concepts, or refresh the manifest/index/log.
---

# Wiki Ingest Workflow

Use this workflow to compile raw source files into the generated markdown wiki.

## Steps

1. Run `npm run manifest` and inspect `.brain/manifest.json` for files with `status: new` or `status: stale`.
2. Read each target raw file. Primary inbox sources should normally be under `raw/inbox/processed/` after `brain.sh ingest`.
3. Determine whether the source is an article, paper, chat, project note, trading experiment, architecture note, security note, code snapshot, or project material.
4. Create or update one source-oriented page under `wiki/summaries/` when the file contains useful knowledge.
5. Update related pages under `wiki/concepts/`, `wiki/entities/`, `wiki/projects/`, `wiki/decisions/`, `wiki/experiments/`, `wiki/qa/`, and `wiki/contradictions/` only when the source materially changes those pages.
6. Keep every generated factual claim traceable through `source_files` or `sources` frontmatter.
7. Preserve contradictions and unresolved questions.
8. Update `.brain/manifest.json` entries to `processed` after successful ingest and include the generated summary path when possible.
9. Append a concise entry to `wiki/log.md`.
10. Run `npm run index` and `npm run lint`.
11. Summarize changed files, important conclusions, contradictions, and open questions.

## PDF sources

- For PDFs, prefer matching wrappers under `raw/extracted/inbox/processed/*.pdf.md`. For `raw/inbox/processed/example.pdf`, use `raw/extracted/inbox/processed/example.pdf.md`.
- Treat `.pdf.md` wrappers as derived readable representations of the PDF, not as independent sources.
- Generated wiki pages must cite final processed paths, not temporary `raw/inbox/<file>` paths.
- Use source references like:

```yaml
source_files:
  - raw/inbox/processed/example.pdf
  - raw/extracted/inbox/processed/example.pdf.md
```

- If a source still appears directly under `raw/inbox/`, treat it as not normalized yet and warn in `wiki/log.md`.
- If an extracted wrapper is empty or suspiciously short for a non-trivial PDF, avoid unsupported claims and warn in `wiki/log.md`.
- Never edit original source files except through the deterministic `process-inbox` move step controlled by `brain.sh`.

## Page naming

- Use lowercase kebab-case filenames.
- Prefer stable names over date-heavy names unless chronology matters.
- Do not create duplicate pages for the same concept/entity/project.

## Quality bar

A good ingest result contains:

- one short summary of the source
- important facts and decisions
- links to related existing wiki pages
- source path references
- explicit uncertainty where applicable
