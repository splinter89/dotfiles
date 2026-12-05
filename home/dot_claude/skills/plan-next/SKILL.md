---
name: plan-next
description: Show the remaining work of a /plan-md plan. That is the steps that are not done and the open questions, each with a short note on its context.
argument-hint: "[plan file, defaults to the current plan]"
disable-model-invocation: true
---

Show the remaining work in the plan file. The user runs this skill to see what to do next.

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

Give each step one status: done, partly done, or not started. If the evidence is not clear, mark the step as unverified. Do not mark a step as done without evidence.

The approval step is done when the user approved the plan in this conversation, or when another step shows progress. Otherwise the approval step is not started.

A question has an answer when the plan states the answer, or when the user gave the answer in this conversation.

## Output

- Show two groups in this order: "Steps," then "Questions."
- In each group, list the remaining items in the plan's order.
- If the approval step is not done, show it first in the "Steps" group, with the label "Approval." Show it as a task for the user. Do not ask for approval.
- Show at most 12 items in total.
- If the plan has nested items and the full list is too long, show only the top-level items. Omit their sub-items.
- If you omit items, write one line after the list with the number of omitted items.
- Keep the number or label of each item from the plan (e.g. `3.` or `Q3`). If the plan's items have no numbers, use plain bullets. Do not renumber.
- For each step, show its status (partly done, not started, or unverified) and one short line of context.
- For each question, add one or two lines of context: what the question affects (a decision, step, file area, or acceptance criterion), and what the answer changes.
- If the plan records that an item is blocked by another item, show the blocker.
- If no items remain, say so in one line.
- Do not answer the questions. Do not recommend options unless the user asks.

## Rules

- Read-only: do not edit the plan file or other files.
- Do not paste other sections of the plan.
