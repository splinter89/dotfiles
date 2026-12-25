# dotfiles

Personal machine setup with `chezmoi` and secrets encrypted with `age`.

- **Linux (main):** EndeavourOS + Hyprland + ML4W, `chezmoi` sets up everything except what ML4W owns
- **Windows (secondary):** the app list, some configs, and scripts

## Fresh Linux machine

1. Install the base OS following [the system guide.](docs/SYSTEM.md)
2. Re-check [the ML4W boundary](docs/BOUNDARY.md#refreshing-the-boundary) if needed.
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

## Fresh Windows machine

1. Install [scoop](https://scoop.sh)
2. Run chezmoi:
   ```powershell
   scoop install git chezmoi
   chezmoi init --apply splinter89
   ```
   Enter the prompted values and the age passphrase. chezmoi imports the scoop buckets and apps from [packages/scoop.json](packages/scoop.json), then puts the configs in place.
3. Install the other necessary apps by hand. These lists are for reference only:
   - [packages/windows-portable.txt](packages/windows-portable.txt)
   - [packages/winget-others.txt](packages/winget-others.txt)
   - [packages/winget.json](packages/winget.json)
4. Set up what chezmoi doesn't apply by itself:
   - Cursor [Bibata-Modern-Ice-Windows.zip](https://github.com/ful1e5/Bibata_Cursor/)
   - AutoHotkey
      - Download [VirtualDesktopAccessor.dll](https://github.com/Ciantic/VirtualDesktopAccessor/) into `~/.config/autohotkey`
      - Start AutoHotkey at login:
        ```powershell
        Set-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' autohotkey "`"$HOME\.config\autohotkey\autohotkey.ahk`""
        ```
   - Turn on "Run at startup" in Magpie's settings, which creates its scheduled task.
   - SSH: [replace the built-in OpenSSH](docs/SSH.md#replacing-the-built-in-openssh) and load the key from KeePassXC.
   - Import ESET Internet Security settings from `~/bunker/misc/eset_internet_security.xml`.
   - Clone the Mindwtr tasks repo, which `~/.local/bin/mindwtr-git.ps1` backs up after each session:
     ```powershell
     git clone git@github.com:splinter89/mindwtr.git "$env:APPDATA\mindwtr"
     ```
   - SmartGit
      - Register with the license from `~/bunker/misc/smartgit.lic`.
      - Pin the app to the taskbar by hand (it should use the fixed version path instead of "current"), future app updates will auto-update the pin.
   - Copy the Equalizer APO files from `~/bunker/misc/equalizer-apo` into `C:\Program Files\EqualizerAPO\config`.
   - Notepad4 in `C:\Program Files\Notepad2`
      - To install or update, download the 64-bit zip from [scoop's manifest](https://github.com/ScoopInstaller/Extras/blob/master/bucket/notepad4.json) and check its hash, then copy its files except `*.ini-default`.
      - After the first install, hardlink its settings to scoop's copy with [link-settings.ps1](home/private_bunker/misc/notepad4/link-settings.ps1).
   - Technitium
      - Restore its settings and install its watchdog following [the guide](home/private_bunker/misc/technitium/README.md).
      - Set the desktop's IPv4 DNS to `127.0.0.1` and its IPv6 DNS to `::1` and `::`. Don't disable IPv6.
      - Set the phones' DNS to the desktop's IPv4 address only.
      - Check that UDP port 53 is open in the desktop's firewall.
      - Add the addresses that Windows expects to `C:\Windows\System32\drivers\etc\hosts`. You must have admin rights to edit this file. Windows uses these addresses to check the internet connection. If these entries are not in the file, Windows reports "No Internet access" when it checks before Technitium starts at boot. The values come from `ActiveDnsProbeHost`, `ActiveDnsProbeContent`, and their `V6` variants in `HKLM\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet`:
        ```
        131.107.255.255     dns.msftncsi.com
        fd3e:4f5a:5b81::1   dns.msftncsi.com
        ```
   - Apply the registry tweaks
      - [Disable Cortana.reg](home/private_bunker/misc/Disable-Cortana.zip)
      - [Remove 3D Objects Folder (64-bit Windows).reg](home/private_bunker/misc/Remove-3D-Objects-Folder.zip)
   - Vivaldi
      - Install the Tampermonkey extension and add the userscripts from `~/.local/share/browser/userscripts`. Its README lists the ones to keep disabled.
      - Block the OCR component that runs on PDFs. Close Vivaldi, then replace its `screen_ai` folder with a read-only file, so Vivaldi can't download the component again:
        ```powershell
        $p = "$env:LOCALAPPDATA\Vivaldi\User Data\screen_ai"
        Remove-Item $p -Recurse -Force -ErrorAction SilentlyContinue
        (New-Item $p -ItemType File).IsReadOnly = $true
        ```
   - qBittorrent
      - Theme [Nightseed Alternative](https://github.com/Xtenso/qbittorrent-theme)
      - IP filter from [ipfilter.app](https://www.ipfilter.app)
   - Zed editor
      - Font "DankMono Nerd Font" from [saifulapm/my-fonts](https://github.com/saifulapm/my-fonts)
      - Extension "LaTeX" from [rzukic/zed-latex](https://github.com/rzukic/zed-latex)

### Refreshing the app lists

After installing or removing apps, export scoop from nushell:

```nu
scoop export | save -f packages/scoop.json
```

Edit the winget lists by hand.

## References

- [age](https://age-encryption.org)
- [chezmoi](https://www.chezmoi.io)
- [EndeavourOS](https://endeavouros.com)
- [Hyprland](https://hypr.land)
- [ML4W](https://www.ml4w.com/os/)
