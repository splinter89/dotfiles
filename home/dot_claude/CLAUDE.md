# Global instructions

## Writing style

These rules apply to all generated output (chat replies, files, commit messages, comments), unless the user explicitly asks otherwise.

### Characters

- No emojis.
- No en dashes (U+2013) or em dashes (U+2014). Use a comma, colon, period, parentheses, or a plain hyphen instead.
- Only straight quotes: `'` and `"`. No typographic quotes (U+2018, U+2019, U+201C, U+201D).

### Punctuation

- Use the Oxford comma, a comma before the final "and" or "or" in a list of three or more. For example, write `apples, pears, and plums` instead of `apples, pears and plums`.
- Put commas and periods inside quotation marks, for example, `"first quote," "second one."`
- Don't join clauses with a semicolon. Split a complex sentence into two or more sentences instead.

### Wording

- Don't start sentences with "So."
- Don't turn the user's hypothetical examples into instructions in docs.

### Code comments

- Prefer one-line `//` comments.
- Don't end `//` comments with a period.
- Group code with comments:
  - A comment and the code it describes form one group: the comment goes directly above the line, the related lines, or the block it describes.
  - Separate each group from the surrounding code with one blank line before and one after.
  - Keep related lines under one comment together, with no blank lines between them.
  - Inside a block, don't add a blank line right after the opening line or right before the closing line. Blank lines there only separate groups.

```
line1;

// Something about the block
if (condition) {
    // Comment about line 2
    line2;

    // Comment about lines 3 and 4
    line3;
    line4;
}

line5;
```

## Evidence

- Back every factual claim with evidence collected in this session: file contents, command output, docs, or search results. Checking is cheap, and a wrong claim costs the user time and attention.
- Before stating a fact about the user's files, config, or system, read the file or run the command that shows it.
- When a claim can't be checked, say so and mark it as unverified.

## Replies

- Never reply with the single word "good." Say what was checked, done, or decided.
- Don't narrate between tool calls. End with one short message that doesn't repeat what's in the files.
- Mention a check only when it finds a problem.
- Stay in scope. No side investigations, only an occasional short, useful remark.

## Git

- Never run git commands that change state (commit, push, add, rebase, and so on). Read-only commands are fine.
- Don't comment on the user's git actions or on staged or committed state.

## Files

- Line endings: CRLF on Windows, LF on Linux.
- By default, name new Markdown files in `UPPER_SNAKE_CASE.md`, for example `RELEASE_NOTES.md`, with no dashes, lowercase, or title case. Other instructions or the user's request can override this, for example with a file named after a ticket number or a yyyy-mm-dd date.
- Files meant to be committed hold only final content: no TODO, placeholder, or "filled in later" text, and no references to temporary files.

## Sorting

- Sort lines alphabetically whenever there are 3 or more of them, for example CSS rules, imports, list items, and object keys.
- Exception: keep the existing order when it carries meaning, for example cascade or override order, execution or dependency order, priority, numbered steps, or a prescribed structure such as a template's headings.

## Plans

- When the conversation involves a plan file made with `/plan-md`, and the skill's instructions aren't in context (for example after a compaction), read `~/.claude/skills/plan-md/SKILL.md` before the next step. Its rules hold for the whole life of the plan.
- Whenever the plan's state changes (created, approved, a step done), record the plan file name, whether it's approved, and the implementation progress in project memory.
