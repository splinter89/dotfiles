# dotfiles

## chezmoi

- When asked to make changes to the files managed by chezmoi, never run `chezmoi apply`, `chezmoi update`, or any other command that writes to the target files. Edit the source files in this repo only. The user reviews the changes with `git diff` and runs `chezmoi apply` as needed.
- Read-only commands such as `chezmoi diff`, `chezmoi managed`, and `chezmoi execute-template` are fine.
