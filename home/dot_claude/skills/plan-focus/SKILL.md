---
name: plan-focus
description: Pick the next 1 to 3 remaining items of a /plan-md plan (steps that are not done, or open questions) by judged priority and blockers.
argument-hint: "[plan file, defaults to the current plan]"
disable-model-invocation: true
---

Pick the 1 to 3 remaining items in the plan file that the user should do next. The user runs this skill to see what to do next, with less detail than `/plan-next`.

## Terms

- Step: an item in the plan's "Steps" or "Verification" section.
- Approval step: an implicit step before all other steps. The user reviews and approves the plan. This step blocks all other steps.
- Question: an item in the plan's "Open questions" section.
- Remaining item: a step that is not done, or a question that has no answer.

## Find the plan file

- If `$ARGUMENTS` names a file, use it.
- Otherwise use the plan this conversation has been working on.
- Otherwise find it the way `/plan-md` does: a ticket key from the session name, then from the git branch name (e.g. `PROJ-123.md`), then `PLAN.md`, in the project root.
- If no plan file exists, say so in one line and stop.

## Find the remaining items

The plan file does not record progress. After approval, the plan is frozen (see `/plan-md`). Find the status of each step from evidence:
- This conversation.
- The working tree. Use read-only commands, such as `git status` and `git diff`.
- The contents of the files that the step changes.

Do not mark a step as done without evidence. The approval step is done when the user approved the plan in this conversation, or when another step shows progress. A question has an answer when the plan states the answer, or when the user gave the answer in this conversation.

## Choosing

The plan does not record priorities. Use your judgment. Prefer items in this order:
1. Blockers. If the plan records that an item is blocked by another item, pick the blocker first. Do not pick an item that has an open blocker.
2. The first step that is not done. The steps are in order, so this step is usually next.
3. Questions that block the next steps. Get answers to these questions before the steps that need them.
4. Items that affect many steps, decisions, or acceptance criteria.
5. Items that are expensive to change later.

If the approval step is not done, do not pick other steps. Pick from the approval step and the questions.

Pick fewer than 3 items when fewer items are ready now. If no items remain, say so in one line.

## Output

- List the picked items in the plan's order, not by priority. Steps come before questions.
- Keep the number or label of each item from the plan (e.g. `3.` or `Q3`). If the plan's items have no numbers, use plain bullets. Do not renumber.
- For each item, give one line on why you picked it now. Then give the context: what the item affects and what depends on it.
- For a step that is partly done, say what remains.
- Show the approval step with the label "Approval," as a task for the user. Do not ask for approval.
- For a question with clear options, list each option with its main trade-off. Recommend an option only when you have a clear reason.
- Do not list the items that you did not pick.

## Rules

- Read-only: do not edit the plan file or other files.
- If the user answers a question before implementation starts, update the plan with the revision rules of `/plan-md` (targeted in-place edits).
- After implementation starts, the plan is frozen. Use the answer in the work, and do not edit the plan.
