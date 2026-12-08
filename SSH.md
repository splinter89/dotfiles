# SSH

SSH on Windows uses Win32-OpenSSH 10.4, and `~/.ssh/config` forces a hybrid post-quantum key exchange. Each machine has one SSH key, stored only in KeePassXC. KeePassXC adds the key to the SSH agent when you unlock the database, and removes the key when the database locks.

## Setup

- Client and agent: Win32-OpenSSH `10.4.0.0p1-Preview` from winget (`Microsoft.OpenSSH.Preview`), pinned, in `C:\Program Files\OpenSSH`. The built-in Windows 10 client is removed.
- `~/.ssh/config` (chezmoi): every host gets `AddressFamily inet`, `KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512`, `IdentitiesOnly yes`, and `IdentityFile ~/.ssh/desktop-ed25519.pub`. `github.com` and `gist.github.com` also get `User git`.
- git: `core.sshCommand` points to `~/.local/bin/git-ssh`. When the agent has no key, the script opens KeePassXC and waits up to 60 seconds for the unlock. Then it runs `C:/Program Files/OpenSSH/ssh.exe`. SmartGit runs the same git, so SmartGit uses the same SSH client.
- Key: KeePassXC entry `desktop` in the `software > ssh-keys` group, Ed25519, added to GitHub as `desktop`. chezmoi manages its public key `~/.ssh/desktop-ed25519.pub`.
- Clones of personal GitHub repos use an SSH `origin`. Git Credential Manager holds no GitHub account.
- GitHub mirrors: `backup-github.ps1`, which you run by hand while KeePassXC is unlocked.

## Replacing the built-in OpenSSH

Run these commands in an elevated PowerShell, unless a step says otherwise.

1. Check which capabilities are installed, then remove the built-in client. If `OpenSSH.Server` shows as `Installed`, remove it too. No restart was necessary.
   ```powershell
   Get-WindowsCapability -Online -Name OpenSSH*
   Remove-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
   ```
2. Install the client only, and pin it:
   ```powershell
   winget install --id Microsoft.OpenSSH.Preview --override "/quiet ADDLOCAL=Client"
   winget pin add --id Microsoft.OpenSSH.Preview
   ```
   The MSI puts `C:\Program Files\OpenSSH\` first in the system PATH and installs no `sshd.exe`. The old `C:\Windows\System32\OpenSSH\` PATH entry stays after you remove the capability. Delete that entry by hand in the system environment variables.
3. Start the agent:
   ```powershell
   Set-Service ssh-agent -StartupType Automatic
   Start-Service ssh-agent
   ```
4. Open a new, non-elevated shell. `ssh -V` shows `OpenSSH_for_Windows_10.4p1 Win32-OpenSSH-GitHub, LibreSSL 4.3.3`. This command shows both algorithms and no error:
   ```powershell
   ssh -G github.com | Select-String kexalgorithms
   ```
5. Set up the key in KeePassXC:
   - In Tools > Settings > SSH Agent, enable the SSH agent and select "Use OpenSSH."
   - Create an entry named after the machine, for example `desktop` in the `software > ssh-keys` group.
   - In the SSH Agent tab of the entry, generate an Ed25519 key with the same `desktop` comment.
   - Tick add on unlock and remove on lock. Keep confirmation off (see [Known gaps](#known-gaps)).
   - Lock and unlock the database. Then `ssh-add -l` shows the key.
6. Add the public key to GitHub (Settings > SSH and GPG keys) as an authentication key. Save the public key as `~/.ssh/<machine>-ed25519.pub`, and add it to chezmoi:
   ```powershell
   chezmoi add ~/.ssh/desktop-ed25519.pub
   ```
7. Run `chezmoi apply`. The managed `known_hosts` already holds the host keys of `github.com` and `gist.github.com`, so both connections succeed with no host key prompt:
   ```powershell
   ssh -T git@github.com
   ssh -T git@gist.github.com
   ```
   For a new host, accept its host key on the first connection. Then save the changed `known_hosts` to chezmoi with `chezmoi re-add ~/.ssh/known_hosts`.
8. Switch each clone of a personal GitHub repo to SSH. Then remove the GitHub account from Git Credential Manager:
   ```powershell
   git remote set-url origin git@github.com:splinter89/<repo>.git
   git credential-manager github logout splinter89
   ```

## Decisions

- **Win32-OpenSSH 10.4 Preview.** As of December 2026, it's the only Windows-native build with post-quantum key exchange. Its agent serves the `\\.\pipe\openssh-ssh-agent` pipe that KeePassXC writes to. Its "non-production ready" label is an accepted risk.
  - The built-in 9.5p2 has no post-quantum key exchange. [PowerShell/Win32-OpenSSH#2433](https://github.com/PowerShell/Win32-OpenSSH/issues/2433) shows no plan to update it through Windows Update.
  - scoop's `openssh` needs a global install for the agent service, and a global install breaks the non-elevated `scoop import`.
  - Git's bundled OpenSSH uses an MSYS2 agent socket, which KeePassXC doesn't support.
- **Pinned**, so an upgrade happens only during the twice-yearly check.
- **Forced post-quantum key exchange for every host by default.** A server without it fails instead of downgrading. A `Host` block above `Host *` in `~/.ssh/config` can still override it for one host.
- **`AddressFamily inet` for every host.** IPv4-only connections make git over SSH much faster with Bitbucket and GitLab.
- **One Ed25519 key per machine, only in KeePassXC.** No private key file exists on disk. The KeePassXC database (KDBX4, AES-256 or ChaCha20, Argon2id) protects the key with post-quantum-safe symmetric encryption.
  - The key only makes signatures. An attacker who breaks the key later can't decrypt a recorded session with it. A quantum attacker would have to forge a signature during the connection. The key exchange makes the session encryption post-quantum. The same applies to GitHub's classic host key.
- **Public keys in chezmoi**, so a fresh machine gets them without a manual step.
- **No lifetime limit.** When KeePassXC locks, by hand or by its inactivity timer, it removes the key.
- **Automatic pushes may fail.** Mindwtr and the Obsidian vault push to GitHub on their own. While KeePassXC is locked, each push opens KeePassXC and fails if you don't unlock it within 60 seconds. The commits are still created, and Dropbox still syncs.
- **Manual GitHub mirrors** (`backup-github.ps1`), so no unattended key file is necessary.

## Known gaps

- **No confirmation per use.** The Win32 10.4 agent refuses the confirmation constraint. When confirmation is on, KeePassXC reports "Agent refused this identity." While KeePassXC is unlocked, any program that runs as the user can sign with the key.
- **Classic signatures.** The key and GitHub's host key are Ed25519, not post-quantum. See the check below.

## Twice-yearly post-quantum signature check

The hybrid post-quantum key type `ssh-mldsa44-ed25519` (upstream OpenSSH 10.6) needs support from three parties. Check each party twice a year:

- **GitHub** accepts the key type when this output contains `ssh-mldsa44-ed25519`. On 2026-12-07, the output listed only classic and `sk-` types.
  ```powershell
  ssh -vvv -T git@github.com 2>&1 | Select-String server-sig-algs
  ```
- **KeePassXC** can read the key type after a release includes [keepassxreboot/keepassxc#13522](https://github.com/keepassxreboot/keepassxc/pull/13522). The request is [keepassxreboot/keepassxc#13507](https://github.com/keepassxreboot/keepassxc/issues/13507), with milestone 2.9.0.
- **Win32-OpenSSH** supports the key type when [its releases page](https://github.com/PowerShell/Win32-OpenSSH/releases) shows a release based on upstream 10.6 or newer.

When all three parties support it:

1. Unpin and upgrade Win32-OpenSSH.
2. Generate an `ssh-mldsa44-ed25519` key in the KeePassXC entry of the machine.
3. Add the new public key to GitHub.
4. On the machine, save the new public key as `~/.ssh/<machine>-mldsa44-ed25519.pub`, and add it to chezmoi with `chezmoi add`. In the SSH config (`home/private_dot_ssh/config.tmpl`), point `IdentityFile` to that file.
5. Remove the Ed25519 key from GitHub.

Never generate ML-DSA keys with Win32-OpenSSH 10.4. Its experimental ML-DSA support uses an `@openssh.com` key type, and OpenSSH 10.6 dropped that type. Keys of that type must be generated again.
