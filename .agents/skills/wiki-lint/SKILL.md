---
name: wiki-lint
description: Fix quality issues in the generated wiki. Use when npm run lint reports broken links, missing source references, stale manifest entries, orphan pages, or weak page metadata.
---

# Wiki Lint Workflow

Use this workflow to repair wiki quality problems.

## Steps

1. Run `npm run check`.
2. Inspect warnings and errors.
3. Fix generated files under `wiki/` only. Do not edit `raw/` unless explicitly asked.
4. Rebuild `wiki/INDEX.md` after structural changes.
5. Append a concise entry to `wiki/log.md` if meaningful content changed.
6. Run `npm run check` again.
7. Report what was fixed and what remains.

## Common fixes

- Add missing frontmatter to generated pages.
- Add `source_files` or `sources` references.
- Resolve broken wikilinks by updating links or creating genuinely needed pages.
- Merge duplicate pages.
- Mark stale pages as `status: stale` when source files changed.
