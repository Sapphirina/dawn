---
name: memory
description: Writes a correction or a durable fact into MEMORY.md or USER.md right away, without waiting for the dream. Use when the person corrects something L1 says, asks to "remember this", sets a convention that must hold from the next session, or when an entry is out of date.
---

# Write to the short memory during a session

`MEMORY.md` (the agent's notes: world, environment, conventions, techniques, open threads; up to 2,200 characters) and `USER.md` (the person; up to 1,375) wake up with every session. The dream consolidates them from the Journal, but a correction made today would only arrive tomorrow. This skill closes that gap, without taking from the Journal its role as the source.

## 1. Decide whether to write now

Write now when the next session would be wrong without the change: the person corrected L1, asked to remember, set a convention, or an entry is out of date and there is evidence. What can wait a night goes only to the Journal. The trivial, the ephemeral, data dumps and credentials stay out.

## 2. Choose the file

- `USER.md`: who the person is, how they like to talk, the commitments of living together.
- `MEMORY.md`: the agent's world and bonds, the environment, conventions and corrections, techniques that worked, open threads.

Read the whole file first. If an entry on the subject exists, adjust it instead of adding another.

## 3. Check the fact

If the fact is about the environment and can be checked in the repository, check it before writing. A fact about the person, a preference or a decision of theirs is what they said.

## 4. Journal first

Record the change with the skill `journal`, saying what changed and why: the Journal is the only source the dream accepts.

## 5. Write the entry

- Entries separated by a line holding only `§`, one statement per entry, no headings, in the agent's language.
- No sources or file paths: the source is in the Journal. A pointer to the KnowledgeDB is by note id.
- A sentence the next session understands without context.

Above 80% of the limit, consolidate before adding. Check with the engine, which fixes the limits and exits 1 when a file is over its limit or holds an empty entry:

```sh
trama memory status --check
```

## 6. Commit

One commit `feat(memory): ...` or `fix(memory): ...`. With a GitHub remote, a branch and a PR to `main` that the person merges.
