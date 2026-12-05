---
name: img
description: "WIP, not finished or tested. Read a clipboard image saved in a fixed shared folder, for Linux environments (e.g. Docker containers) where Claude Code can't access the clipboard."
argument-hint: "[filename, defaults to the newest image] [what to do with it]"
disable-model-invocation: true
---

> **WIP:** this skill is a draft. Location, host-side tooling, and behavior are not final and not tested. Linux only. Not needed on Windows.

## Goal

Let the user give Claude Code a clipboard image when Claude Code has no clipboard access. This happens when Claude Code runs with restricted permissions, e.g. inside a Docker container. There, the usual paste hotkeys do nothing.

## Idea

1. On the host, the user saves the clipboard image into a fixed folder that the container can read (e.g. a bind mount).
2. `/img` reads the image from that folder with the Read tool and uses it as if the user pasted it.

## Draft behavior

- Image folder (TBD, placeholder): `/tmp/claude-clipboard/`
- No arguments: use the most recently modified image (`.png`, `.jpg`, `.jpeg`, `.gif`, or `.webp`) in the folder.
- With arguments (`$ARGUMENTS`): if the first word matches a file in the folder, use that file. Treat the rest as the instruction for what to do with the image.
- If the folder is missing or has no images, say so in one line and stop.
- Do not delete or move images.

## Open items

- Final folder path and how it's mounted into containers.
- Host-side helper to dump the clipboard to the folder (e.g. `xclip -selection clipboard -t image/png -o > /tmp/claude-clipboard/clip.png`, or `wl-paste --type image/png` on Wayland), possibly run with a hotkey.
- Whether to keep one fixed file name (overwrite) or timestamped files.
- Cleanup of old images.
- Testing.
