# dotfiles

Personal machine setup with `chezmoi` and secrets encrypted with `age`.

- **Linux (main):** EndeavourOS + Hyprland + ML4W, `chezmoi` sets up everything except what ML4W owns
- **Windows (secondary):** the app list, some configs, and scripts

## Fresh Linux machine

1. Install the base OS following [the system guide.](SYSTEM.md)
2. Re-check [the ML4W boundary](BOUNDARY.md#refreshing-the-boundary) if needed.
3. Run `chezmoi`:
   ```bash
   sudo pacman -S --needed git chezmoi age
   chezmoi init --apply splinter89
   ```
   Enter the prompted values, the `age` passphrase, and the sudo password. `chezmoi` installs packages including Hyprland, configs, system files, services, and network profiles. However, it does not install ML4W.
4. Manually install ML4W: download the script from [its guide](https://www.ml4w.com/os/getting-started/install), read it, and run it.
5. Reboot, log in on the TTY, and start Hyprland:
   ```bash
   start-hyprland
   ```
   In the "Welcome App" that opens on the first login, choose "Display Manager" to install SDDM with the ML4W theme, then reboot.
6. Apply the remaining tweaks from [the ML4W fork.](https://github.com/splinter89/ml4w)

## References

- [age](https://age-encryption.org)
- [chezmoi](https://www.chezmoi.io)
- [EndeavourOS](https://endeavouros.com)
- [Hyprland](https://hypr.land)
- [ML4W](https://www.ml4w.com/os/)
