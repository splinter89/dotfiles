---
name: plan-next
description: Show the remaining open questions of a /plan-md plan, each with a short note on its context.
argument-hint: "[plan file, defaults to the current plan]"
disable-model-invocation: true
---

Show the open questions that are still unresolved in the plan file, with enough context to understand each one.

## Find the plan file

- If `$ARGUMENTS` names a file, use it.
- Otherwise use the plan this conversation has been working on.
- Otherwise pick it the way `/plan-md` does: a ticket key from the session name, then from the git branch name (e.g. `PROJ-123.md`), then `PLAN.md`, in the project root.
- If no plan file exists, say so in one line and stop.

## Output

- Read the plan's "Open questions" section. If it says "None" or has no unresolved items, say so in one line.
- List the unresolved questions in the plan's order, at most 12 items.
- If the questions are nested and listing every one would be too long, list only the top-level items and skip their subitems.
- If items are left out, say how many in one line after the list.
- Keep each item's number or label from the plan (e.g. `3.` or `Q3`). If the plan's items have none, use plain bullets. Never renumber.
- For each item, add a short note (one or two lines) with the context needed to understand it: what it affects (a decision, step, file area, or acceptance criterion), and what depends on the answer.
- If the plan records that an item is blocked by another, show that.
- Don't answer the questions or recommend options unless the user asks.

## Rules

- Read-only: don't edit the plan file or anything else.
- Don't paste other sections of the plan.
