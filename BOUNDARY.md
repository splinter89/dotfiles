# The ML4W boundary

Generated for **ML4W 2.17** (stable `.dotinst` tag `2.17`) and **ml4w-dotfiles-installer 0.3.1**.

## TLDR

- Before installing ML4W newer than **2.17**, or with an installer newer than **0.3.1**, run [Refreshing the boundary](#refreshing-the-boundary). Then update every part of this file marked **[UPDATE]**, update `home/.chezmoidata/ml4w.yaml`, and raise both versions above.
- Never run `chezmoi add` on anything in the [ML4W-owned paths](#ml4w-owned-paths) tables.
- Never run `ml4w-pacman`, `ml4w-change-shell`, or `ml4w-network`. chezmoi owns that state (see [Shared system state](#shared-system-state)).

**[UPDATE]** marks version-specific content: tables, versions, URLs, file names, and `grep` patterns. In code blocks it is a `# UPDATE:` comment.

## Overview

chezmoi and ML4W must never manage the same path:

- **ML4W** (and the [fork](https://github.com/splinter89/ml4w) on top of it) owns everything in the tables below.
- **chezmoi** owns everything else.

The two tools work in opposite ways:

- **ML4W** copies its `dotfiles/` folder into `~/.mydotfiles/com.ml4w.dotfiles.stable/`, then **symlinks every top-level entry** of it into `$HOME`, and every entry of its `.config/` into `~/.config/`. Anything already at those paths is moved to `~/.mydotfiles/backups/`.
- **chezmoi** writes real files.

This means chezmoi must not create a path ML4W will link, and must not write anywhere *inside* a linked directory. A write there would land in ML4W's sandbox.

## Rules

- Every `$HOME` path in the tables is listed in `home/.chezmoidata/ml4w.yaml`, and `home/.chezmoiignore` ignores each of them and everything under it.
- **Never** run `chezmoi add` (and especially never `chezmoi add --follow`) on anything in the tables.
- A pre-apply check aborts if any chezmoi target resolves into `~/.mydotfiles/`.
- A drift guard enforces the shared system state chezmoi owns (see [Shared system state](#shared-system-state)).
- **[UPDATE]** **Shared touch points:**
  - Fish: the fork's fish config sources `~/.secrets/env.fish` to set env vars. `~/.secrets/` is chezmoi-owned and holds the encrypted secrets. ML4W/fork owns every other fish file.
  - Bash/zsh: ML4W's `.bashrc` and `.zshrc` also source `~/.bashrc_custom` and `~/.zshrc_custom` if they exist. Those are plain `$HOME` files, so chezmoi can own them.

## ML4W-owned paths

**[UPDATE]** **Symlinked into `$HOME`** (from `dotfiles/` in the ML4W repo):

| Location | Entries |
|---|---|
| `~/` | `.bashrc` `.zshrc` `.gtkrc-2.0` `.Xresources` |
| `~/.config/` | `bashrc/` `btop/` `fastfetch/` `fish/` `gtk-3.0/` `gtk-4.0/` `hypr/` `kitty/` `matugen/` `ml4w/` `ml4w-dotfiles-settings/` `ohmyposh/` `qt6ct/` `quickshell/` `rofi/` `swaync/` `vim/` `walker/` `waybar/` `wlogout/` `xsettingsd/` `zshrc/` `chromium-flags.conf` `edge-flags.conf` |

**[UPDATE]** **Written as real files by ML4W setup scripts and helper installers:**

| Path | Written by |
|---|---|
| `~/.mydotfiles/` | installer (sandbox + backups) |
| `~/.config/ml4w-dotfiles-installer/` | installer (profile config) |
| `~/.local/bin/ml4w-dotfiles-installer`, `~/.local/share/ml4w-dotfiles-installer/` | stable bootstrap script |
| `~/.local/state/ml4w-dotfiles-installer/` | installer logs |
| `~/.local/bin/oh-my-posh` | `setup/post.sh` |
| `~/.local/bin/ml4w-dotfiles-settings`, `~/.local/share/ml4w-dotfiles-settings/` | helper `ml4w-dotfiles-settings` |
| `~/.local/share/quickshell-overview/` | helper `ml4w-quickshell-overview` |
| `~/.local/share/hypr-app-switcher/` | helper `hypr-app-switcher` |
| `~/.local/bin/ml4w-dock`, `~/.local/share/ml4w-dock/`, `~/.config/ml4w-dock/` | helper `ml4w-dock` |
| `~/.local/bin/ml4w-powermenu`, `~/.local/share/ml4w-powermenu/`, `~/.config/ml4w-powermenu/` | helper `ml4w-powermenu` |
| `~/.local/bin/ml4w-walker`, `~/.local/share/ml4w-walker/`, `~/.local/state/ml4w-walker/`, `~/.cache/ml4w-walker/`, `~/.config/elephant/` | helper `ml4w-walker` |
| `~/.local/share/icons/{kora,kora-pgrey,Bibata-Modern-Amber,Bibata-Modern-Classic,Bibata-Modern-Ice}` | `setup/_icons.sh`, `setup/_cursors.sh` |
| `/usr/share/fonts/{FiraCode,Fira_Sans,Material-Icons}` | `setup/_fonts.sh` |
| `~/.local/state/ml4w-os-hyprland/`, `~/.cache/ml4w/` | ML4W at runtime |
| pipx `pywalfox`, AUR `grimblast-git`, XDG user dirs | `setup/post-arch.sh`, `setup/post.sh` |

## Shared system state

Some ML4W scripts change system state outside `$HOME`. The installer never runs them. They are started by hand from the ML4W Welcome App or Settings app.

**[UPDATE]**

| Script | Changes | Owner |
|---|---|---|
| `ml4w-install-sddm` | installs and enables `sddm`, writes `/usr/share/sddm/themes/ml4w/` and `/etc/sddm.conf` | ML4W. chezmoi manages nothing SDDM-related. |
| `ml4w-network` | starts and enables `NetworkManager` if it isn't running, then opens `nmtui` | chezmoi (netplan with `systemd-networkd`, NetworkManager disabled). Don't run this script. |
| `ml4w-pacman` | toggles options in `/etc/pacman.conf` with `sed` | chezmoi. Don't run this script. |
| `ml4w-change-shell` | changes the login shell with `chsh`, installs oh-my-posh | chezmoi (`loginShell` data value). Don't run this script. |

`/etc/pacman.conf`, the login shell, and the network stack are too low level for ML4W to own. Ownership by chezmoi is enforced, not left to memory. A drift guard script, `run_after_60-drift-guard.sh.tmpl`, runs on **every** `chezmoi apply`. It is a plain `run_after_` script on purpose: a `run_onchange_` script only re-runs when its source changes, and here the installed state is what drifts.

- For every system file chezmoi owns (such as `/etc/pacman.conf`), it compares the installed file with chezmoi's copy. On a difference it prints a warning with the diff and restores chezmoi's copy.
- It compares the login shell (`getent passwd "$USER"`) with `loginShell`. On a difference it prints a warning and runs `chsh`.
- It checks that `NetworkManager` is disabled and `systemd-networkd` is enabled. On a difference it prints a warning and fixes it.

Running one of these ML4W scripts on chezmoi-owned state is therefore undone by the next `chezmoi apply`, and the warning shows what was reverted.

## Refreshing the boundary

Run this before `chezmoi apply` on a freshly installed system, on any Linux box with `git`, `curl`, and `jq`. It checks what the stable ML4W installer would install **today**.

**[UPDATE]** **The patterns below can be outdated too.** Every `# UPDATE:` line in the steps matches the URLs, file names, and write styles found in ML4W 2.17 and its helpers. A new release can write files in ways they miss (for example `sed -i`, `rsync`, `>>`, `printf ... >`, `install -D`, helpers downloaded from hosts other than GitHub). Read the diff from step 3 for such cases, and widen the patterns here when you find one, so the next check catches more.

1. See what the stable bootstrap pulls: the installer tag and the `.dotinst` URL.
   ```bash
   # UPDATE: bootstrap URL and the variable names it uses
   curl -s https://ml4w.com/os/stable | grep -nE 'TAG=|--install'
   ```
2. Read the `.dotinst` and clone ML4W at that tag:
   ```bash
   # UPDATE: .dotinst URL printed by step 1
   DOTINST=https://raw.githubusercontent.com/mylinuxforwork/dotfiles/main/hyprland-dotfiles-stable.dotinst
   curl -s "$DOTINST" | jq -r '.id, .source, .tag, .subfolder'
   SRC=$(curl -s "$DOTINST" | jq -r .source)
   TAG=$(curl -s "$DOTINST" | jq -r .tag)
   W=$(mktemp -d)
   git clone -q "$SRC" "$W/ml4w"
   git -C "$W/ml4w" checkout -q "$TAG"
   ```
3. **What changed since the last check.** If the ML4W version at the top of this file equals `$TAG`, skip to step 4.
   ```bash
   # UPDATE: ML4W version at the top of this file
   OLD=2.17
   # UPDATE: folders to diff
   git -C "$W/ml4w" diff --stat "$OLD" "$TAG" -- dotfiles setup
   git -C "$W/ml4w" diff "$OLD" "$TAG" -- setup dotfiles/.config/ml4w/scripts
   ```
4. **Symlinked entries.** Compare with the first table:
   ```bash
   ls -A "$W/ml4w/dotfiles"
   ls -A "$W/ml4w/dotfiles/.config"
   ```
5. **Setup scripts.** Look for writes outside the symlinked folders:
   ```bash
   # UPDATE: write patterns
   grep -nE 'ln -s|cp |mv |install |tee|mkdir|sed -i|rsync|> *"?(\$HOME|~)|/etc/|/usr/|systemctl|chsh|pipx|curl|wget|git clone' "$W"/ml4w/setup/*.sh
   ```
6. **Helper installers and ML4W scripts.** List every URL the setup scripts pull, then check each script. Also re-check the ML4W scripts that touch system state (see [Shared system state](#shared-system-state)):
   ```bash
   grep -ohE 'https?://[^ )"]+' "$W"/ml4w/setup/*.sh | sort -u
   # for each script URL:
   # UPDATE: write patterns
   curl -s <url> | grep -nE 'INSTALL_DIR=|BIN_DIR=|_DIR=|ln -s|cp |install |sed -i|\.config/|/etc/|systemctl|make install'
   # UPDATE: ML4W scripts folder and system state patterns
   grep -lE 'sudo|/etc/|systemctl|chsh' "$W"/ml4w/dotfiles/.config/ml4w/scripts/*
   ```
   Some helpers run `make install`. For those, read their `Makefile` (`BIN_DIR`/`LIB_DIR`) in the helper's repo.
7. **[UPDATE]** **Installer itself.** Only needed if the installer tag from step 1 is newer than the installer version at the top of this file. In `mylinuxforwork/ml4w-dotfiles-installer` at that tag, check `lib/utils.sh` (`deploy_symlinks`, `copy_with_blacklist`) and the `Makefile`.
8. Update every **[UPDATE]** part of this file, raise the versions at the top, and update `home/.chezmoidata/ml4w.yaml`. Then make sure nothing chezmoi manages collides:
   ```bash
   # UPDATE: every entry from the ML4W-owned paths tables
   chezmoi managed | grep -E '^(\.bashrc|\.zshrc|\.gtkrc-2\.0|\.Xresources|\.config/(bashrc|btop|fastfetch|fish|gtk-[34]\.0|hypr|kitty|matugen|ml4w|ohmyposh|qt6ct|quickshell|rofi|swaync|vim|walker|waybar|wlogout|xsettingsd|zshrc|elephant)\b|\.mydotfiles)'
   ```
   It should print nothing.

After ML4W is installed, this lists the real symlinks it created, as a cross-check:

```bash
find ~ ~/.config -maxdepth 1 -lname '*.mydotfiles*' -printf '%p -> %l\n'
```
