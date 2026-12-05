---
name: copy-md
description: Re-output the previous response (or content the user points to) as raw Markdown inside a single code block for easy copy-paste.
argument-hint: "[what to reformat, defaults to your previous response]"
disable-model-invocation: true
---

Reformat content as Markdown inside one fenced code block so the user can copy it out of the terminal verbatim.

**What to reformat**
- No arguments: your previous response in this conversation.
- With arguments (`$ARGUMENTS`): the content they identify, e.g. "the exclude list," "the plan from earlier," a file path, or literal text.
- If the content is ambiguous, pick the most recent content that matches and say which one in one line after the block.

**How**
- Output exactly one fenced code block tagged `markdown`. If the content itself contains triple backticks, use a longer fence (four or more backticks).
- Keep the substance: same items, wording, and order. Fix only what Markdown needs (headings, list markers, inline code, and tables).
- Do not add commentary, summaries, or new content inside the block.
- No preamble before the block. After the block, add at most one short line, and only when needed (e.g. which content you picked).
- Do not write a file unless the user asks.
