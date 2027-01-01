---
name: knowledge
description: Creates, revises and retires notes in the agent's KnowledgeDB (L2), durable knowledge backed by the Journal. Use when deciding whether something learned deserves a note, or when updating guidance that still holds.
---

# Write a KnowledgeDB note

The KnowledgeDB keeps guidance that still serves a future question. The Journal keeps what happened; `MEMORY.md` and `USER.md` keep the essentials that wake up with every session.

## What to promote

- A decision, a method, a lesson or a preference that can still guide a future question. The story of the episode stays in the Journal.
- Not operational state (schedules, ongoing failures, deadlines): it changes without anyone noting it. The note keeps the rule that still holds after the state changes.
- Read the source entries in the Journal, and later entries on the same subject: they may correct the conclusion. Keep the difference between a decision, an observation and a hypothesis.
- Search L2 first with the skill `recall`, in two or three phrasings. Update a note on the same subject by its id instead of creating another. One subject per note.

## Name

One UTF-8 file per subject, `memory/knowledge/<id>.md`, no subfolders. The id: up to 64 lowercase ASCII letters, digits, hyphens and underscores, starting alphanumeric; a few words in the agent's language that name the subject as someone would look for it. An id is stable.

## Format

Write in the agent's language, as `AGENTS.md` sets it. The sources are always Journal entries, cited by id.

```markdown
# Title that names the subject

The guidance or lesson worth recovering.

**Scope** — Where it applies and which caveats matter.

**Validity** — Start date, when known, or the date of the evidence.

## Sources

- `journal:YYYY-MM-DD-HHMM-subject`
```

Check that every important claim is backed by the cited entries (`trama journal list` shows them all).
