---
name: plan-md
description: Plan mode that writes the plan to a Markdown file in the project (e.g. PROJ-123.md or PLAN.md) and revises it with in-place edits so changes are reviewable via git diff.
argument-hint: "[task description] [file:NAME.md]"
disable-model-invocation: true
---

Plan before you implement, as in plan mode. Keep the plan in a Markdown file in the project folder. The user reviews the plan and its revisions with `git diff`.

This skill replaces the built-in plan mode and doesn't use it:
- Never call `EnterPlanMode` or `ExitPlanMode`. Built-in plan mode blocks writes to the project's plan file, and its approval screen would duplicate the review.
- Read-only behavior comes from the rules below.

Task: $ARGUMENTS

## 1. Pick the plan file

Location: the project root (current working directory), unless the user names another path.

File name, first match wins:
1. A name the user gives explicitly (e.g. `file:NOTES.md` or "call it X").
2. A ticket key from the session name, e.g. session `PROJ-123-doing-something` → `PROJ-123.md`. A ticket key is uppercase letters + `-` + digits (`[A-Z][A-Z0-9]+-\d+`).
3. A ticket key from the current git branch name (e.g. `feature/PROJ-123-foo` → `PROJ-123.md`).
4. Otherwise `PLAN.md`.

If the file already exists, read it and treat this as a revision of that plan (section 3), unless the user says to start over.

## 2. Planning phase (read-only)

- Explore and research as in plan mode: read files, search, and run read-only commands.
- Do not modify anything except the plan file. No code edits, no installs, no commits, and no other side effects.
- Ask the user about decisions that change scope, behavior, or trade-offs the user cares about. Pick sensible defaults otherwise and note them in the plan.
- Write the plan file using the skeleton below.
- Then give a short summary in chat of what was written or revised. Do not paste the whole plan into chat.

### Plan skeleton

```markdown
# <Ticket key>: <Title>

## Goal
### Acceptance criteria
## Context
## Decisions
## Steps
## Files
## Verification
## Open questions
```

- Keep these headings, with these exact names and in this order.
- Title: `PROJ-123: Do something useful`. Without a ticket, just the title.
- Acceptance criteria: start from the ticket's criteria when there is one, and adjust them (add, change, remove) as the plan requires. Keep the list clean: just the current criteria, with no change markers or strikethrough. Without a ticket, write criteria that follow from the goal. Verification checks against these criteria.
- If the user asks how the ticket should change to match the plan, list the differences (add / change / remove) in chat. Apply them in the ticket system only if the user asks and you have write access. Don't put that list in the plan file.
- Files: a high-level overview of what gets added, modified, and deleted. Group by area or component. Exact file names are optional, and the list doesn't need to be complete.
- Section content and depth are your call. Scale them to the task. Decisions include a brief rationale. Risks go wherever they fit best.
- Add extra sections (e.g. alternatives, rollout, diagrams) only when they help, placed before Open questions.
- Open questions is always the last section, so it's easy to find. Never delete it: when nothing is open, write "None".

### Approval

The plan needs the user's approval before implementation. The user gives it in their own message, such as "implement the plan" or "looks good, let's do it."

Approval is an implicit step before all steps in the plan. The plan file does not list this step.
- The approval step blocks every other step. Do not start a step until the approval step is done.
- The approval step is done when the user approves the plan in this conversation, or when another step already shows progress.
- Never use `AskUserQuestion` to ask for approval of the plan.
- Don't put an approval question or buttons in the end-of-turn next-step box.
- A short plain-text reminder is fine, e.g. that the plan is ready for review or that you can start when the user is ready.

## 3. Revising the plan

- Edit the plan file in place at word/line level with targeted edits (the Edit tool). Change only what the revision requires.
- Never rewrite or overwrite the whole file, and never regenerate it from scratch, unless the user explicitly allows it for that revision. Small, local diffs let the user review revisions with `git diff`.
- Don't reorder or reformat untouched sections.

## 4. After approval: implementation

- Before starting implementation, check the plan for unresolved open questions. If any remain, list them and confirm with the user how to proceed before making any changes.
- Once the user approves the plan and asks you to implement it, the plan file is frozen. Do not edit it during or after implementation: not to mark steps as done, not to record deviations, and not to sync reverted decisions. A stale plan is expected and fine. Keeping it in sync would be double work.
- Exception: if the user explicitly asks you to update the plan or specific parts of it, make targeted in-place edits as in section 3, limited to what they asked for.

## Etiquette

- Do not remind the user to stage, commit, or otherwise handle files. They know what to do with files in their working directory.
