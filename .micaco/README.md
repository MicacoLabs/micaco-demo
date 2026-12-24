# Micaco's sandboxes in micaco-demo

This folder holds what Micaco's sandbox layer needs in this repository. `micaco sync` writes this README, `install.sh`, `uninstall.sh` and everything in `kits/`; do not edit them, since `micaco check` reports a difference and the next `sync` overwrites them, refusing only while an edit is unstaged. `profile.toml`, `package.json`, `package-lock.json`, `.npmrc` and `.gitignore` are the project's.

## Set up a clone

On a Mac with Apple silicon and [Homebrew](https://brew.sh), from the repository root:

```sh
bash .micaco/install.sh
micaco setup --login
micaco claude                  # or micaco codex
```

`install.sh` refuses, changing nothing, a Homebrew uv or Node.js older than the versions this release was tested with, naming `brew upgrade uv` or `brew upgrade node`, and warns about a newer series; it also refuses an installed sbx of another version than the pinned one. It changes nothing until it has listed its steps, every package npm will install with its version and download URL, any package without an integrity to check it against, and `.micaco/.npmrc`'s settings, and you type `yes`: it installs uv and Node.js through Homebrew when either is missing; uv's own install of the Python Micaco runs on, when uv lacks it; the pinned sbx cask, when it is missing; runs `npm ci --ignore-scripts` in `.micaco/`; records this checkout's lockfile and `.npmrc` as trusted on this Mac; puts the launcher `micaco` at `~/.local/bin/micaco`; and runs `micaco check`. It never replaces a `~/.local/bin/micaco` it did not write, and runs no mise on the Mac.

Until this Mac trusts the checkout's `.micaco/package-lock.json` and `.micaco/.npmrc` as they are, `micaco` runs nothing from it and names `bash .micaco/install.sh`; run it again after a pull that changes either. If your shell does not find `micaco`, add `~/.local/bin` to your `PATH`, as `install.sh` says. Typing `claude` or `codex` starts the assistant on the Mac, outside any sandbox.

## Daily use, upgrades and removal

[The sandbox guide](https://github.com/MicacoLabs/micaco/blob/cli@0.1.0/docs/guides/sandbox.md), for this release, covers the daily commands, adding or removing an assistant, upgrading, rolling back and removing Micaco from the project. After pulling an upgrade or a rollback, run `bash .micaco/install.sh` again.

## Leave the project on one Mac

```sh
bash .micaco/uninstall.sh
```

It lists the project's sandboxes, its state folder, its Keychain item, this checkout's line in the Mac's trust record and, while it is the one an `install.sh` wrote, the launcher `~/.local/bin/micaco`, and asks; another project's `install.sh` writes the launcher again. Each sandbox is deleted through `micaco reset`, which lists work not yet retrieved and asks again; retrieve it first with `micaco review`. It changes no file in the repository. It prints, without running it, the command that removes the sbx cask, since other projects on the Mac may use it, and ends with the command that removes Micaco from the repository: `.micaco/node_modules/@micaco/cli/bin/micaco remove --all`.

## Secrets

Micaco runs no secret scan on the work the assistants push. Turn on GitHub's push protection for this repository, or put a secret scan in the profile's `check`.
