---
name: wiki-query
description: Answer broad, scoped, and comparative questions from the whole second-brain wiki and raw sources. Use when asked what the knowledge base says, what we decided, what evidence exists, how sources compare, or how a domain topic should be synthesized.
---

# Wiki Query Workflow

Use this workflow to answer questions from the knowledge base. General questions search the whole second brain; scoped questions only narrow the search when the user names a source, author, project, topic, or folder.

## Scope rules

- For broad domain questions, search all relevant wiki pages and raw/extracted sources. Do not ask which book or source unless the question explicitly requires a specific source or author.
- Prefer `wiki/INDEX.md`, `wiki/concepts/`, `wiki/summaries/`, `wiki/projects/`, `wiki/decisions/`, and `wiki/syntheses/` before raw sources.
- Use raw and extracted sources when wiki coverage is incomplete, citations are needed, or claims are important, contested, or stale.
- Answer as a synthesis across all relevant sources.
- If the answer is based mostly on one source, say that clearly.
- If sources disagree, preserve the disagreement instead of forcing one answer.
- If the knowledge base has no relevant material, say so and suggest sources to ingest.

## Steps

1. Determine whether the user asked a broad question or explicitly scoped it to a source, author, project, topic, or folder.
2. Search `wiki/INDEX.md` first.
3. Search relevant wiki folders, especially `wiki/concepts/`, `wiki/summaries/`, `wiki/projects/`, `wiki/decisions/`, and `wiki/syntheses/`, using `npm run search -- <terms>` or direct shell search.
4. Read the most relevant wiki pages.
5. Inspect linked raw/extracted sources when wiki coverage is incomplete, citations are needed, or the answer is important, contested, or stale.
6. Separate facts, inferences, decisions, contradictions, and open questions.
7. Cite file paths in the answer. Use line numbers only if available from the tool/output being used.
8. If the wiki is insufficient, say what was missing and which raw files should be ingested next.

## Answer format

Prefer this structure:

```text
Conclusion
Evidence
Contradictions / uncertainty
Sources used
Next useful action
```

Keep answers concise unless the user asks for a report.
