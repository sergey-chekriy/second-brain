# Workflows

## Daily ingest

Shell/operator mode:

1. Copy files into `raw/inbox/` or a light domain folder under `raw/`. `raw/inbox/` is only a drop zone.
2. Run:

```bash
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review   # only if needed
./scripts/brain.sh verify
```

3. Review the report and diff.
4. Commit with `./scripts/brain.sh commit "Ingest new sources"`.

## Interactive Codex Mode

When the user is already inside an active Codex session, do not run workflow commands that spawn another Codex process:

```bash
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review
./scripts/brain.sh query "..."
./scripts/brain.sh synthesize "..."
```

Run only deterministic preparation:

```bash
./scripts/brain.sh prepare-ingest
```

Then use the current session:

```text
Use $wiki-ingest to update wiki pages, index, log, and manifest.
Run npm run check, git status --short, and git diff --stat.
Use $wiki-verify to review the current git diff without editing.
Do not commit automatically.
```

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

## PDF ingest

```bash
cp ~/Downloads/architecture-report.pdf raw/inbox/
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh commit "Ingest architecture report"
```

`ingest` first moves direct inbox files into `raw/inbox/processed/`, then extracts PDFs before manifest refresh. It writes wrappers such as `raw/extracted/inbox/processed/architecture-report.pdf.md` and leaves the original PDF untouched.

Path flow:

```text
raw/inbox/architecture-report.pdf
-> raw/inbox/processed/architecture-report.pdf
-> raw/extracted/inbox/processed/architecture-report.pdf.md
-> wiki pages cite processed paths
```

Manual commands:

```bash
./scripts/brain.sh process-inbox
./scripts/brain.sh extract-pdfs
./scripts/brain.sh prepare-ingest
```

Install `pdftotext` from Poppler on macOS if needed:

```bash
brew install poppler
```

## Query

```bash
./scripts/brain.sh query "<question>"
```

General questions search the whole second brain. Start with `wiki/INDEX.md`, then relevant `wiki/concepts/`, `wiki/summaries/`, `wiki/projects/`, `wiki/decisions/`, and `wiki/syntheses/`; use raw/extracted sources when wiki coverage is incomplete or citations are needed.

Scoped questions can name a source, topic, project, or folder:

```bash
./scripts/brain.sh query "Answer only from source: raw/inbox/processed/system-design-book.pdf"
```

Do not ask which source to use unless the user explicitly requires a specific source or author.

## Remove source

```bash
./scripts/brain.sh remove-source --dry-run "architecture-report.pdf"
./scripts/brain.sh remove-source "architecture-report.pdf"
```

`remove-source` removes knowledge-base outputs and references for a source. It removes generated derivatives, moves dedicated wiki pages to `wiki/_removed/`, updates index/log/manifest, and preserves original raw files by default.

Reprocess explicitly:

```bash
mv raw/inbox/processed/architecture-report.pdf raw/inbox/architecture-report.pdf
./scripts/brain.sh ingest
./scripts/brain.sh verify
```

## Synthesis

```bash
./scripts/brain.sh synthesize "<task>"
```

## Maintenance

```bash
npm run check
codex "Use $wiki-lint. Fix wiki quality issues shown by npm run lint. Do not edit raw sources."
```
