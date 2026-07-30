---
name: wiki-synthesis
description: Create cross-source analysis, architecture memos, research summaries, decision notes, reports, or reusable output from multiple wiki/raw sources.
---

# Wiki Synthesis Workflow

Use this workflow to create cross-source analysis.

## Steps

1. Search `wiki/INDEX.md` and relevant wiki folders for the topic.
2. Read related summaries, concepts, projects, decisions, experiments, and contradictions.
3. Inspect raw sources for high-stakes or ambiguous claims.
4. Create the requested output in `outputs/` or a durable synthesis page in `wiki/syntheses/`, depending on the task.
5. Separate:
   - source-backed facts
   - decisions already made
   - inferences
   - assumptions
   - risks
   - contradictions
   - open questions
6. Add source references in frontmatter and inline notes where needed.
7. Append a concise entry to `wiki/log.md` when adding a durable wiki synthesis.
8. Run `npm run index` and `npm run lint` if wiki pages changed.

## Output quality

The result should be useful without rereading all sources, but it must not hide uncertainty or source conflicts.
