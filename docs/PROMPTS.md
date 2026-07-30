# Useful Codex Prompts

## Interactive Codex Mode

```text
Process new inbox files using the interactive second-brain workflow.
Do not run ./scripts/brain.sh ingest because it spawns nested Codex.
Run deterministic preparation steps only, then use $wiki-ingest directly.
After ingest, run npm run check and use $wiki-verify directly.
Do not commit automatically.
```

```text
Remove this source from the active knowledge base using dry-run first:
<filename>

Preserve original raw source by default.
Remove generated derivatives and active wiki references only after showing the plan.
Do not commit automatically.
```

```text
Use $wiki-query. Answer this across the whole second-brain knowledge base unless I name a source scope. Use wiki first and raw/extracted sources as needed:
<question>
```

General query:

```text
Use $wiki-query. What are the key principles of system design?
```

Scoped query:

```text
Use $wiki-query. Answer only from source: raw/inbox/processed/system-design-book.pdf
```

Comparative query:

```text
Use $wiki-query. Compare what the knowledge base says about sharding, replication, and caching.
```

```text
Use $wiki-synthesis. Create a source-backed synthesis for:
<task>
```

## Direct Skill Prompts

```text
Use $wiki-ingest. Ingest normalized files from raw/inbox/processed and derived PDF wrappers from raw/extracted/inbox/processed. Create/update summary, concept, entity, project, decision, contradiction pages as needed. Update wiki/INDEX.md and wiki/log.md. Do not edit raw files.
```

```text
Use $wiki-verify. Review the current git diff against final processed raw sources and PDF wrappers. Find hallucinations, missing sources, stale raw/inbox links, duplicates, raw edits, broken structure, and risky claims. Do not edit files.
```

```text
Use $wiki-fix-review. Fix reviewer findings in generated files only, including stale raw/inbox links when final processed files exist. Do not edit raw files. Update index/log and run checks.
```

```text
Use $wiki-remove-source. Safely remove <source> from the active knowledge base. Preserve original raw files, remove generated derivatives, move dedicated wiki pages to wiki/_removed, update index/log/manifest, and run checks.
```

```text
Use $wiki-query. What do we know about <topic>? Search the whole second brain unless I name a source. Answer with concise conclusions, source-backed bullets, contradictions, sources used, and open questions.
```

```text
Use $wiki-synthesis. Build an architecture memo from all sources related to <topic>. Separate facts, assumptions, decisions, risks, and next actions.
```

```text
Use $wiki-lint. Run npm run check, inspect warnings, fix generated wiki pages, update index/log, and leave raw files untouched.
```
