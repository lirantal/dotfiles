# dotfiles

Personal macOS setup managed by [chezmoi](https://www.chezmoi.io/) and [Homebrew Bundle](https://docs.brew.sh/Brew-Bundle-and-Brewfile).

## Scope

This repo currently manages:

- zsh loader and modular config under `~/.config/zsh`
- Git config, SSH commit signing preferences, public allowed signers, and global ignore rules
- GPG agent preferences
- Husky user init for Git hooks that need the `fnm` Node toolchain
- npm config
- Starship prompt under `~/.config/starship.toml` and `~/.config/starship/`
- Ghostty config under `~/.config/ghostty/config`
- Finicky browser routing config
- gh-cp aliases
- APM manifests (`~/.apm/apm.yml`, `config.json`, and `apm.lock.yaml`)
- [Brewfile](Brewfile) for the apps and tools installed by the bootstrap
- [apps.md](apps.md) for manual installs and first-run setup
- portable Codex preferences, enabled plugins, custom skills, and custom pets

It intentionally does not track local/private files such as:

- `~/.config/zsh/env.local.zsh`
- GitHub CLI auth hosts, SSH keys, GPG keys, and npm auth tokens
- shell history, Atuin history, zoxide databases, caches, or generated backups
- Ghostty generated files under `~/.config/ghostty/auto/`
- APM's generated module installation under `~/.apm/apm_modules/`
- Codex credentials, conversations, attachments, generated content, caches,
  worktrees, installed plugin caches, and local database state

## Codex: Managing Portable Preferences Without Copying Host State

`~/.codex/config.toml` mixes portable preferences with machine-local and
sensitive state. A direct copy would publish project paths and trust decisions,
marketplace metadata, generated integration settings, application paths, and
possibly secrets added to MCP configuration later.

This repo therefore manages only an explicit allowlist of portable values:

```text
.chezmoitemplates/codex-preferences.toml  # safe, portable desired values
dot_codex/modify_private_config.toml      # merges them into the owner-only live config
dot_codex/rules/private_default.rules     # portable execution policy
dot_codex/skills/                         # selected personal skills only
dot_codex/pets/                           # selected custom pets only
.chezmoiignore                            # credentials/runtime-data guardrails
```

The preferences template contains model defaults, approval and sandbox
preferences, portable MCP servers, enabled plugin declarations, and desktop
preferences. It deliberately excludes `[projects]`, `[marketplaces]`, generated
MCP helpers, notification binary paths, and per-path host settings.

`modify_private_config.toml` is a private chezmoi modify template. Chezmoi passes the existing
host file through `.chezmoi.stdin`; the template parses both TOML documents,
deep-merges the portable preferences over the host configuration, and writes the
result back. Unknown host keys are preserved but never copied into the Git
repository:

```gotemplate
{{- /* chezmoi:modify-template */ -}}
{{- $current := dict -}}
{{- if .chezmoi.stdin -}}
{{-   $current = fromToml .chezmoi.stdin -}}
{{- end -}}
{{- $desired := includeTemplate "codex-preferences.toml" . | fromToml -}}
{{- $merged := mergeOverwrite (deepCopy $current) $desired -}}
{{- $merged | toToml -}}
```

The source file must be named `modify_private_config.toml`, without a `.tmpl` suffix.
The `chezmoi:modify-template` marker enables template evaluation. `toToml`
normalizes formatting and does not preserve comments, so semantic comparison is
more meaningful than textual formatting when reviewing the first application.

To change a portable Codex preference:

```sh
chezmoi cd
$EDITOR .chezmoitemplates/codex-preferences.toml
chezmoi diff ~/.codex/config.toml
chezmoi apply ~/.codex
```

Do not run `chezmoi re-add ~/.codex/config.toml`: the live file contains the
local data this pattern is designed not to capture. Also note that deleting a
key from `codex-preferences.toml` only stops managing that key; the merge leaves
an existing host value untouched. Remove it from the live file separately, or
use `deleteValueAtPath` in the modify template when deletion must be enforced.

Add new personal assets by naming them explicitly:

```sh
chezmoi add ~/.codex/skills/<skill-name>
chezmoi add ~/.codex/pets/<pet-name>
```

Do not recursively add all of `~/.codex`, and do not use `--exact` for the
skills or pets parent directories. Codex owns system skills and generated
entries alongside personal ones. Marketplace plugin identities and enabled
flags belong in the preferences template; downloaded plugin installations under
`~/.codex/plugins` remain ignored and reproducible.

### Codex Execution Policy

`~/.codex/rules/default.rules` is safe to manage as a complete file because it
contains intentional policy without credentials, host paths, or generated
state. Chezmoi's `private_` source attribute preserves owner-only target
permissions. The current rules allow outside-sandbox execution only for
routine, read-only GitHub inspection:

- `gh auth status`
- `gh run list`, `view`, and `watch`
- `gh pr list`, `view`, `checks`, `diff`, and `status`

Mutating commands such as `gh run rerun`, `gh pr create`, and `gh pr merge`
remain unmatched and therefore continue through the normal approval and
escalation path.

After changing the live rules file, validate representative allowed and
unmatched commands before re-adding it:

```sh
codex execpolicy check --pretty \
  --rules ~/.codex/rules/default.rules gh pr checks 123
codex execpolicy check --pretty \
  --rules ~/.codex/rules/default.rules gh pr merge 123
chezmoi add ~/.codex/rules/default.rules
chezmoi diff ~/.codex/rules/default.rules
```

The first policy check should return `"decision": "allow"`; the second should
return an empty `matchedRules` list. Review the chezmoi diff before committing
because an overly broad prefix rule can silently widen future host execution.

### Reusing This Pattern for Other Mixed or Sensitive Files

Use the same approach when a single configuration file contains both portable
preferences and secrets, account identifiers, host paths, or generated state:

1. Define a small, reviewed allowlist in `.chezmoitemplates/`; never start by
   committing a redacted copy of the complete live file.
2. Add a `modify_` target that parses `.chezmoi.stdin`, merges the allowlist over
   the existing document, and serializes the result.
3. Put secrets in environment variables, the OS keychain, a password manager,
   or chezmoi-encrypted files rather than in the portable template.
4. Add `.chezmoiignore` rules for adjacent credentials, databases, histories,
   caches, generated output, and installation directories. Ignore rules protect
   files and directories; they cannot filter individual keys inside a file.
5. Manage selected asset directories explicitly and avoid `--exact` wherever
   the application also creates or installs neighboring entries.
6. Before committing, render or apply in dry-run mode, parse the result, confirm
   local-only keys remain on the host, and scan the staged source for known path,
   account, token, and metadata patterns.

The governing rule is to version durable intent, not a snapshot of application
state.

## New Mac Bootstrap

Install the macOS Command Line Tools if prompted:

```sh
xcode-select --install
```

Install [Homebrew](https://brew.sh/) and follow its shell setup instructions.
On Apple Silicon, make Homebrew available in the current terminal:

```sh
eval "$(/opt/homebrew/bin/brew shellenv)"
```

Install chezmoi, initialize this repository, and run the bootstrap:

```sh
brew install chezmoi
chezmoi init https://github.com/lirantal/dotfiles.git
"$(chezmoi source-path)/scripts/bootstrap-macos.sh"
```

The bootstrap installs the packages in `Brewfile`, makes Node.js 26.5.0 the
`fnm` default, and applies the dotfiles. The tracked Husky init loads the
`fnm` runtime for Git hooks. Complete the first-run steps in [apps.md](apps.md).

### Prompt to paste into Codex

```text
Set up this replacement Apple Silicon Mac from https://github.com/lirantal/dotfiles.
I’ll transfer my data separately. Use the repo’s approved Brewfile and managed
configs. Keep the GitHub repo read-only during this setup.

1. Read AGENTS.md, the New Mac Bootstrap section in README.md, and apps.md.
   Check for the macOS Command Line Tools and Homebrew. Set up any missing
   prerequisites using the guide. I’ll handle admin and system prompts.
2. Install chezmoi with Homebrew. On a fresh machine run
   chezmoi init https://github.com/lirantal/dotfiles.git. If a source checkout
   already exists, confirm its remote and review local changes before applying.
   Then run "$(chezmoi source-path)/scripts/bootstrap-macos.sh".
3. Run the Verify the new Mac checklist in apps.md and report any drift:
   brew bundle check --no-upgrade --file "$(chezmoi source-path)/Brewfile"
   chezmoi status
   chezmoi verify
   Check the shell tools and app launches you can test. I’ll handle first-run
   sign-ins and macOS permissions.
4. Follow the Git SSH signing section in apps.md for a new device-specific
   key. Recheck GitHub’s hybrid signature support and help me verify a
   signed test commit once the key is available. Leave signing passphrases,
   biometric prompts, and account authentication to me.

Finish with what you installed, what you verified, and what still needs
my input or my data transfer.
```

## Daily Use

In zsh, use fzf with Ctrl-T to insert a file or directory and Alt-C to jump to
a directory. Use Ctrl-R for Atuin history search. Homebrew installs both
tools and zsh loads their integrations automatically.

Run `y` from zsh to browse with Yazi. When you quit, the shell stays in
the directory you reached in Yazi. Run `yazi` directly to browse without
changing the shell's working directory.

Review changes to the desired dotfiles from the chezmoi source directory:

```sh
chezmoi cd
git status --short
chezmoi status
```

For a reviewed, portable live file, sync only that target back to the repo:

```sh
chezmoi re-add ~/.config/ghostty/config
git diff -- dot_config/ghostty/config
```

When editing the source directly, preview and apply only the intended targets:

```sh
chezmoi diff ~/.config/ghostty/config
chezmoi apply ~/.config/ghostty/config
```

For repo conventions and the review process, see [AGENTS.md](AGENTS.md).
