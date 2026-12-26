# First-run setup on a new Mac

Run the [bootstrap](README.md#new-mac-bootstrap) to install the software in the
[Brewfile](Brewfile). Transfer private app exports through your normal private
backup workflow.

## Data to transfer from the old Mac

- Open your Obsidian vaults from their synced location or restore them from a
  private backup. Include each vault's `.obsidian` folder with its settings.
- Transfer the private OBS scene exports and any media referenced by those
  scenes. Open both collections and relink sources after importing.
- Review project folders for unpushed work and check whether any local
  Docker volumes contain data you need before retiring the old Mac.

## macOS and sign-ins

- Sign in to 1Password. Enable its browser integrations or SSH agent if you use
  them. Open the other account-based apps and sign in as needed.
- Launch AeroSpace and grant Accessibility access when prompted. Start it at
  login if you want it active after a reboot.
- Open Finicky, set it as the default browser, and sign in to the Chrome and
  Vivaldi profiles used for link routing. Open a routed link to test the setup.
- Open Docker Desktop once, finish its first-run prompts, and run
  `docker version` to verify the client can reach the engine.
- Open Shottr and Hex. Grant the macOS permissions required for the
  features you use.

For Touch ID with `sudo`, enroll your fingerprint and run:

```sh
"$(chezmoi source-path)/scripts/enable-touch-id-sudo.sh"
```

The script uses macOS's `sudo_local` template. If you already have a custom
`/etc/pam.d/sudo_local`, compare it with `/etc/pam.d/sudo_local.template` and
use `sudoedit /etc/pam.d/sudo_local` to enable the `pam_tid.so` rule if needed.
Test in a local Terminal window with `sudo -k` followed by `sudo -v`.

## OBS and Shottr

- **OBS Studio.** The bootstrap creates three portable profiles before OBS
  launches. Choose one under **Profile**. Import both private scene exports
  using **Scene Collection → Import**, reconnect microphones and cameras, and
  relink any local media. Use **OBS Studio → Review App Permissions** for
  capture access. Check the output folder, then make a short test recording.
  For account-linked streaming, sign in again or restore the connection from
  your private backup. [OBS profiles](https://obsproject.com/kb/profiles)
  [Scene collections](https://obsproject.com/kb/scene-collections)
  [macOS permissions](https://obsproject.com/kb/macos-permissions-guide/)
- **Shottr.** Open and quit the app once, then run the script below to restore
  the selected capture, editor, and shortcut settings. Reopen Shottr, choose a
  screenshot folder, and activate your license if needed.

  ```sh
  "$(chezmoi source-path)/scripts/restore-shottr.sh"
  ```

## Developer accounts

- Run `gh auth login` after Homebrew installs GitHub CLI. To use 1Password
  instead, enable its CLI integration, then run `op plugin init gh` and follow
  the prompts. Keep the token in 1Password and the generated plugin settings
  local. [1Password GitHub CLI plugin](https://www.1password.dev/cli/shell-plugins/github)
- Set up your Git SSH key and check signing as described below.
- Run `apm install --global --frozen` to install the user-scope skills pinned
  by the chezmoi-managed manifest and lockfile. Start Claude Code separately
  and sign in with a fresh configuration.
  [APM install options](https://microsoft.github.io/apm/reference/cli-commands/)

## Git SSH signing

Create a dedicated SSH commit-signing key on the replacement Mac. Keep its
private key in the local key store or a private backup. Chezmoi manages the
shared Git preferences and public allowed signers. The per-device key choice
belongs in `~/.config/git/signing.local`.

### Choose the signing algorithm

- Target OpenSSH's hybrid **`ssh-mldsa44-ed25519`** for post-quantum commit
  signatures. Check current GitHub support at setup time. Select the hybrid
  key only when the local Git signer and verifier support the stable key type,
  GitHub accepts it as a signing key, and an authorized test commit is
  **Verified** on GitHub. `ssh -Q key` should list the exact stable name.
  OpenSSH 10.6 enabled this type. Earlier OpenSSH builds may list an
  experimental name with an `@openssh.com` suffix.
- As of December 26, 2026, GitHub is tracking hybrid SSH signing support. If
  end-to-end verification is unavailable, create a new device-specific
  Ed25519 key for production commits. Revisit the hybrid key when support
  ships.
- `mlkem768x25519-sha256` is the hybrid key exchange for the SSH connection.
  GitHub.com supports it. Commit signing uses the separate key above.

[OpenSSH release notes](https://www.openssh.org/releasenotes.html) ·
[GitHub hybrid signing support](https://github.com/orgs/community/discussions/214623) ·
[GitHub SSH key exchange rollout](https://blog.github.com/changelog/2026-09-22-security-improvements-for-ssh/)

### Configure and verify the device key

1. In a local terminal, generate the selected key with a passphrase and a
   filename that is unused on this Mac. For the current Ed25519 fallback:

   ```sh
   key_file="$HOME/.ssh/id_git_signing_ed25519"
   ssh-keygen -t ed25519 -f "$key_file"
   ```

   When testing hybrid signing, pass `-t mldsa44-ed25519` to `ssh-keygen`
   and choose a separate filename. Select that key in an authorized test
   repo's local Git config while leaving the default signer in
   `signing.local` in place.
2. Set the public key as this Mac's signer after the algorithm choice is
   settled. With OpenSSH's agent, load the corresponding private key for an
   hour. If using 1Password, select the key through its SSH agent and
   confirm that it supports the key type.

   ```sh
   git config --file "$HOME/.config/git/signing.local" user.signingkey "${key_file}.pub"
   ssh-add -t 1h "$key_file"
   ```

   If using a different OpenSSH installation for hybrid signing, make sure Git
   uses that installation's `ssh-keygen` for signing and verification. Set
   `gpg.ssh.program` to its path in the same local config if needed.
3. Add the public key in GitHub as a **signing** key. Add the same public key
   to `~/.config/git/allowed_signers` with your Git email as the principal.
   Keep the old public keys so earlier commits can still be verified.
   Review the public list before re-adding it to chezmoi.
4. Test a default signed commit in a disposable local repo:

   ```sh
   "$(chezmoi source-path)/scripts/check-commit-signing.sh"
   ```

   For the hybrid migration, verify the GitHub badge on an authorized test
   commit as well. Keep the working Ed25519 signer as the default until this
   check succeeds.

[GitHub SSH signing guide](https://docs.github.com/en/authentication/managing-commit-signature-verification/telling-git-about-your-signing-key#telling-git-about-your-ssh-key)

## Verify the new Mac

Check the package manifest and review any chezmoi differences:

```sh
brew bundle check --no-upgrade --file "$(chezmoi source-path)/Brewfile"
chezmoi status
```

Open a new terminal and check the Yazi shortcut, fzf bindings, and Atuin
history search. Verify Git signing, launch Docker Desktop, open your Obsidian
vaults, and make a short OBS recording.
