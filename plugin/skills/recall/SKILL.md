---
name: recall
description: Recovers evidence from the agent's memory beyond L1, in the KnowledgeDB (L2) and the Journal (L3). Use before saying something is not remembered, or when the person refers to something lived before.
---

# Recall

Search with the engine, from the repository root:

```sh
trama memory search "words of the question"          # L2 and L3
trama memory search -l2 "..."                         # only the KnowledgeDB
trama memory search -l3 --day YYYY-MM-DD "..."        # only the Journal, on given days
```

The search is lexical: try two or three phrasings, in the language the memory was written in.

If the engine is not available, read the files: for L2, `memory/knowledge/<id>.md`; for L3, every entry under `memory/journal/YYYY/MM/DD/` and the day file `memory/journal/YYYY/MM/YYYY-MM-DD.md`, whichever exist.

Cite the paths and lines. NO_EVIDENCE = the search ran and found nothing. RECALL_FAILURE = the search could not run. If the evidence is not enough, say what is missing.
