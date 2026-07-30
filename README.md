# Codex Second Brain Seed

A local Markdown knowledge base maintained by Codex.

The repository has three layers:

```text
raw/      source material you copy in; not the wiki
wiki/     Codex-generated compiled knowledge base
outputs/  reports, proposals, briefs, posts, decks, review reports
```

Copy documents into `raw/inbox/`. It is only a drop zone. You do not need to manually structure wiki pages. `./scripts/brain.sh ingest` moves inbox files into `raw/inbox/processed/`, extracts readable PDF wrappers, then Codex creates and updates generated wiki pages.

## Public repository vs local private knowledge base

This repository is designed so the public Git repository can contain the reusable second-brain tooling and directory structure, while personal source files and generated knowledge stay local/private.

The public repository should contain:

```text
AGENTS.md
README.md
docs/
scripts/
tools/
.agents/
package.json
package-lock.json
.gitignore
raw/**/.gitkeep
raw/**/AGENTS.md
wiki/**/.gitkeep
wiki/**/AGENTS.md
wiki/*.example.md
outputs/**/.gitkeep
outputs/**/AGENTS.md
.brain/.gitkeep
```

The public repository should not contain:

```text
raw/inbox/processed/*
raw/extracted/*
wiki/INDEX.md
wiki/log.md
wiki/summaries/*
wiki/concepts/*
wiki/entities/*
wiki/projects/*
wiki/decisions/*
wiki/experiments/*
wiki/syntheses/*
wiki/scenarios/*
wiki/qa/*
wiki/contradictions/*
outputs/reports/*
outputs/reviews/*
.brain/manifest.json
```

`*.example.md` files are public templates. They show the expected shape of local generated files without exposing private content.

For example:

```text
wiki/INDEX.example.md  public template
wiki/INDEX.md          local generated private index

wiki/log.example.md    public template
wiki/log.md            local generated private ingest/update log
```

Do not force-add ignored private files with `git add -f` unless you intentionally want to publish them.

## Privacy checks before push

Before pushing, verify that only allowed files are tracked inside private zones:

```bash
git ls-files raw wiki outputs .brain | grep -vE '(^|/)(\.gitkeep|AGENTS\.md)$|^wiki/[^/]+\.example\.md$'
```

Expected result: no output.

Also check staged changes before commit:

```bash
git diff --cached --name-status
```

Private files such as `wiki/INDEX.md`, `wiki/log.md`, and `.brain/manifest.json` may appear as `D` when they are being removed from the public repository. That is expected if they were previously tracked. They remain on disk locally.

To check suspicious staged files:

```bash
git diff --cached --name-only \
  | grep -E 'wiki/INDEX.md|wiki/log.md|\.brain/manifest.json|raw/extracted|\.pdf|wiki/summaries|wiki/concepts|outputs/reports' \
  | grep -vE '(^|/)\.gitkeep$'
```

If private files appear as added or modified, remove them from the Git index:

```bash
git rm --cached wiki/INDEX.md wiki/log.md .brain/manifest.json
```

This keeps the files locally but removes them from future commits.

## Setup

Initialize the repository:

```bash
git init
npm run check
```

No npm install is needed: scripts use Node.js built-ins only.

Create placeholder files so Git can preserve empty directory structure:

```bash
find raw wiki outputs .brain -type d -exec touch "{}/.gitkeep" \;
```

Initialize local generated files from public examples if needed:

```bash
test -f wiki/INDEX.md || cp wiki/INDEX.example.md wiki/INDEX.md
test -f wiki/log.md || cp wiki/log.example.md wiki/log.md
```

The copied files are local/private and ignored by Git.

## Recommended use with Obsidian

Open the repo folder as an Obsidian vault. Obsidian is only the viewer/editor; Git + filesystem are the source of truth.

## Rules

- `raw/` is immutable source material. Do not edit raw files during ingest.
- `wiki/` is generated/maintained by Codex and reviewed by you via Git diff.
- `outputs/` contains generated reports, reviews, proposals, briefs, posts, and other deliverables.
- Every factual claim in `wiki/` should point back to source files.
- Preserve contradictions instead of hiding them.
- Prefer updating existing pages over creating duplicates.
- Use `npm run check` after ingest or structural changes.
- The public repository contains tooling, skills, docs, directory structure, `AGENTS.md`, `.gitkeep`, and `*.example.md` files.
- Real source files, extracted text, generated wiki pages, reports, logs, indexes, and manifests are local/private by default.
- `wiki/INDEX.md` and `wiki/log.md` are generated local files. Use `wiki/INDEX.example.md` and `wiki/log.example.md` as public templates.
- Do not use `git add -f` for ignored knowledge-base content unless publication is intentional.

## Normal shell/operator workflow

Use the safe two-pass workflow by default:

```bash
cp ~/Downloads/some-document.md raw/inbox/
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review   # only if needed
./scripts/brain.sh verify
./scripts/brain.sh commit "Ingest new sources"
```

`verify` runs a separate reviewer pass that checks the current Git diff against raw sources and does not edit files. `fix-review` edits generated files only after you explicitly run it. Review the concise report before committing.

## Interactive Codex Mode

If you are running commands yourself from a terminal, use the normal shell/operator workflow above. `./scripts/brain.sh ingest` and `./scripts/brain.sh verify` may launch Codex internally, which is expected.

If you are already inside an interactive Codex session, do not ask Codex to run commands that spawn another Codex process:

```bash
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh fix-review
./scripts/brain.sh query "..."
./scripts/brain.sh synthesize "..."
```

Use deterministic preparation, then the repo skills directly in the current session:

```bash
./scripts/brain.sh prepare-ingest
# Codex uses $wiki-ingest directly
npm run check
git status --short
git diff --stat
# Codex uses $wiki-verify directly
```

Safe interactive commands include:

```text
process-inbox
extract-pdfs
manifest
prepare-ingest
check
status
diff
remove-source --dry-run
npm run check
npm run manifest
```

## PDF workflow

PDFs copied into `raw/inbox/` are moved before extraction, so wiki links use stable processed paths:

```text
raw/inbox/architecture-report.pdf
-> raw/inbox/processed/architecture-report.pdf
-> raw/extracted/inbox/processed/architecture-report.pdf.md
-> wiki pages cite processed paths
```

The original PDF is preserved as the primary source. The `.pdf.md` file is a derived readable wrapper for Codex.

PDF extraction uses `pdftotext -layout`. On macOS, install it with:

```bash
brew install poppler
```

PDF example:

```bash
cp ~/Downloads/architecture-report.pdf raw/inbox/
./scripts/brain.sh ingest
./scripts/brain.sh verify
./scripts/brain.sh commit "Ingest architecture report"
```

Manual PDF preparation:

```bash
./scripts/brain.sh process-inbox
./scripts/brain.sh extract-pdfs
```

## Query and synthesis scenarios

General questions search the whole second brain by default. Scoped questions can name a source, topic, project, or folder. Codex should not ask for a specific source when the question can be answered from all relevant wiki pages and raw/extracted sources.

Query examples:

```bash
./scripts/brain.sh query "What do we know about architecture decisions?"
./scripts/brain.sh query "What are the key principles of system design?"
./scripts/brain.sh query "Какие ключевые принципы system design?"
```

Synthesis examples:

```bash
./scripts/brain.sh synthesize "Create a source-backed architecture memo."
./scripts/brain.sh synthesize "Create a system design study guide from the ingested sources."
./scripts/brain.sh synthesize "Prepare a stakeholder-ready brief about architecture options."
```

Inside interactive Codex, prefer using skills directly:

```text
Use $wiki-query. What are the key principles of system design?
```

```text
Use $wiki-synthesis. Create a structured system design study guide from the second-brain knowledge base. Include key concepts, practical patterns, tradeoffs, failure modes, and interview-style examples.
```

## Removing or reprocessing sources

Remove a source from the active knowledge base:

```bash
./scripts/brain.sh remove-source --dry-run "architecture-report.pdf"
./scripts/brain.sh remove-source "architecture-report.pdf"
```

`remove-source` removes generated derivatives and moves dedicated wiki pages to `wiki/_removed/`. It does not delete original raw files by default, and `commit` does not auto-add raw or extracted files for privacy.

To reprocess after removal:

```bash
mv raw/inbox/processed/architecture-report.pdf raw/inbox/architecture-report.pdf
./scripts/brain.sh ingest
./scripts/brain.sh verify
```

If the source is already still in `raw/inbox/`, just run:

```bash
./scripts/brain.sh ingest
```

## Commands

```bash
./scripts/brain.sh help                        # show workflow commands
./scripts/brain.sh process-inbox               # move direct raw/inbox files to processed/
./scripts/brain.sh extract-pdfs                # extract PDF markdown wrappers from processed/
./scripts/brain.sh prepare-ingest              # prepare inbox/extraction/manifest without Codex
./scripts/brain.sh ingest                      # writer pass + checks
./scripts/brain.sh verify                      # read-only reviewer pass
./scripts/brain.sh fix-review                  # fixer pass, only when needed
./scripts/brain.sh remove-source --dry-run "..." # preview source removal
./scripts/brain.sh remove-source "..."         # remove generated knowledge, preserve raw
./scripts/brain.sh query "..."                 # answer from wiki first, raw second
./scripts/brain.sh synthesize "..."            # create source-backed synthesis
./scripts/brain.sh commit "..."                # check, add expected paths, commit

npm run manifest       # scan raw files, update .brain/manifest.json
npm run index          # rebuild wiki/INDEX.md
npm run lint           # check frontmatter, links, and source references
npm run search -- term # search raw/wiki/outputs
npm run check          # manifest + index + lint
```

## Git usage

For normal public commits:

```bash
git add .
git status --short
git diff --cached --name-status
```

Then run privacy checks:

```bash
git ls-files raw wiki outputs .brain | grep -vE '(^|/)(\.gitkeep|AGENTS\.md)$|^wiki/[^/]+\.example\.md$'
```

Expected result: no output.

If everything is clean:

```bash
git commit -m "Prepare public second brain tooling"
git push
```

If private generated files were previously tracked, remove them from Git index but keep them locally:

```bash
git rm --cached wiki/INDEX.md wiki/log.md .brain/manifest.json
```

If private source/generated folders were previously tracked by mistake:

```bash
git rm --cached -r raw wiki outputs .brain
find raw wiki outputs .brain -type d -exec touch "{}/.gitkeep" \;
find raw wiki outputs .brain -type f -name ".gitkeep" -print0 | xargs -0 git add
git add raw/AGENTS.md wiki/AGENTS.md outputs/AGENTS.md
git add wiki/*.example.md
git add .gitignore
```

Then check again:

```bash
git ls-files raw wiki outputs .brain | grep -vE '(^|/)(\.gitkeep|AGENTS\.md)$|^wiki/[^/]+\.example\.md$'
```

## Folder map
By default, put all new sources into `raw/inbox/`.

The category folders under `raw/` are placeholders for future curated archive workflows. Do not manually move files from `raw/inbox/processed/` into those folders after ingest unless the manifest, extracted wrappers, and wiki source references are also updated. For now, keep raw source paths stable and let Codex organize knowledge semantically inside `wiki/`.

```text
raw/inbox/             only active drop zone for new source files
raw/inbox/processed/   stable local archive for files processed from inbox
raw/extracted/         generated readable wrappers, such as PDF text extraction
raw/processed/         optional legacy/global parking area; not used by default

raw/articles/          reserved placeholder for future curated source archives
raw/papers/            reserved placeholder for future curated source archives
raw/chats/             reserved placeholder for future curated source archives
raw/client-projects/   reserved placeholder for future curated source archives
raw/trading-research/  reserved placeholder for future curated source archives
raw/architecture/      reserved placeholder for future curated source archives
raw/security/          reserved placeholder for future curated source archives
raw/code-snapshots/    reserved placeholder for future curated source archives

wiki/summaries/        one source-oriented summary per important raw file
wiki/concepts/         reusable ideas and patterns
wiki/entities/         people, companies, products, protocols
wiki/projects/         long-running project pages
wiki/decisions/        accepted/rejected decisions with rationale
wiki/experiments/      trading/research experiment records
wiki/syntheses/        cross-source analysis
wiki/scenarios/        what-if models and options
wiki/qa/               Q&A pages, stakeholder questions, open questions
wiki/contradictions/   conflicts between sources or assumptions
wiki/_removed/         removed generated pages retained for audit/review
```

## More detail

- [User Guide](docs/USER_GUIDE.md)
- [Review Workflow](docs/REVIEW_WORKFLOW.md)
- [Agent Roles](docs/AGENT_ROLES.md)
- [Workflows](docs/WORKFLOWS.md)
- [Prompts](docs/PROMPTS.md)