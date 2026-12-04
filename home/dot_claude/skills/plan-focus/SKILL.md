---
name: plan-focus
description: Pick the next 1 to 3 open questions of a /plan-md plan to work on, by judged priority and blockers.
argument-hint: "[plan file, defaults to the current plan]"
disable-model-invocation: true
---

Pick the 1 to 3 open questions from the plan file that should be resolved next, and present them so the user can work on them.

## Find the plan file

- If `$ARGUMENTS` names a file, use it.
- Otherwise use the plan this conversation has been working on.
- Otherwise pick it the way `/plan-md` does: a ticket key from the session name, then from the git branch name (e.g. `PROJ-123.md`), then `PLAN.md`, in the project root.
- If no plan file exists, say so in one line and stop.

## Choosing

The plan doesn't record priorities, so use your judgment. Favor questions that:
- Block other questions. When the plan records that an item is blocked by another, resolve the blocker first, and don't pick an item whose blockers are still open.
- Affect many steps, decisions, or acceptance criteria, or the overall approach.
- Would be expensive to change later.
- Are needed for the earliest steps.

Pick fewer than 3 when fewer are worth working on now. If the "Open questions" section says "None" or has no unresolved items, say so in one line.

## Output

- List the picked questions in the plan's order, not by priority.
- For each picked question, keep its number or label from the plan (e.g. `3.` or `Q3`). If the plan's items have none, use plain bullets. Never renumber.
- For each, give one line on why it's picked now, then the context needed to answer it: what it affects and what depends on it.
- If the options are clear, list them briefly with their main trade-off. Recommend one only when there is a clear reason to.
- Don't list the questions you didn't pick.

## Rules

- Read-only: don't edit the plan file or anything else.
- If the user answers a question afterwards, update the plan following the revision rules of `/plan-md` (targeted in-place edits).
