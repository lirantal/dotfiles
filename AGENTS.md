# Working on these dotfiles

This public repository bootstraps a fresh macOS install. Keep package choices in
`Brewfile`, first-run and manual steps in `apps.md`, and portable dotfiles in
the chezmoi source tree. `scripts/bootstrap-macos.sh` installs the packages and
applies the configured dotfiles.

## Changing the setup

- Review app and tool choices with the owner before adding or removing them.
  An installed app or an old setup note is evidence to review.
- Use a Homebrew formula or cask when it installs the intended software. Check
  third-party tap ownership and renamed casks before adding them.
- Keep employer-managed software, account details, credentials, authenticated
  app state, and host-specific paths out of source control. Keep private
  reference material read-only and out of the repository.
- Use `chezmoi source-path` to locate the checkout. Work on named files and
  inspect their individual changes. Re-add a live file only after reviewing
  its contents for portability and sensitive data.
- Keep mixed app configurations, such as Codex preferences, in a reviewed
  allowlist and a chezmoi modify template. A `private_` source name sets file
  permissions on the destination.
- On a replacement Mac, follow [Git SSH signing](apps.md#git-ssh-signing)
  to provision a new device key. Choose the stable hybrid signature type
  once local and GitHub verification both work. Use a new Ed25519 key in the
  meantime. Keep the private key and per-device signing settings local.
- Use the configured SSH signer when committing on the Mac. Report agent
  access or key failures, and ask the owner before changing an existing
  machine's signing identity.
- Preview targeted chezmoi changes and review the full Git diff before
  committing. Test bootstrap changes in an isolated destination. Get the
  owner's review before pushing.
