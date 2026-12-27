# Add a command-line task list

Terms are defined in [the glossary](../../glossary.md). Tier: Full SDD. The README is published, one of [the SDD policy's cases](../../sdd-policy.md#this-projects-cases), and the new workflow changes what a build trusts. Engineering detail is in [the specification](spec.md).

## Problem and outcome

The demo has no software, and its README still shows a trial hero whose image files were already deleted, so its pictures are broken. Success means a visitor can read the README, add tasks, list them and mark them done from a terminal, and every pull request runs the tests automatically.

## Decision

- **The tool:** a Python program with `add`, `list` and `done`, saving tasks as JSON in one file. It uses only the standard library (`argparse`, `json`). Click and Typer were considered, but three commands don't justify a dependency. uv manages the project with a committed `uv.lock`, as the repository already uses uv, and pytest runs the tests.
- **Safe saving:** each save writes a temporary file, flushes it to disk and renames it over the old one, so a crash or power loss mid-save can't truncate the list. An unreadable file is reported and never overwritten, so a damaged file isn't silently replaced.
- **The workflow:** GitHub Actions, as requested, runs pytest on each pull request, using `actions/checkout` and `astral-sh/setup-uv`. Each control names what it stops:
  - `pull_request`, not `pull_request_target`: fork code never runs with a write token or secrets.
  - A `contents: read` token: a compromised test or dependency can't push.
  - Checkout keeps no credentials: the token isn't left in `.git/config` for a test to read and leak.
  - Actions pinned to full commit SHAs, and a pinned uv version: a moved tag or a new release can't change the build unreviewed.
  - `uv sync --locked`: unreviewed dependency versions aren't installed.
  - A job timeout: a hanging test can't use up runner minutes.
- **The README** is replaced by one covering the tool, its commands and the tests. The `docs/media` files are already gone from `main`.
- **Living documents:** the README describes the tool. The workflow rules above are lasting rules that no check enforces, so they go in [the secure development principles](../../secure-development.md). The test time budget goes in [the testing principles](../../testing.md) (question 7).
- **ADR:** none. A small edit undoes each choice, and no data depends on the file format yet.

## Examples

- `tasks add Buy milk` saves task 1. `tasks list` shows `1 [ ] Buy milk`. After `tasks done 1`, it shows `1 [x] Buy milk`.
- Failure case: `tasks done 7` when there is no task 7 says so, exits with an error and changes nothing.
- Permission case: a fork's pull request runs the tests with a read-only token and no secrets.

## Out of scope

- Editing, deleting, prioritising or dating tasks.
- Two commands changing the list at the same moment. One update may be lost.
- Publishing the package, releases and version tags.
- Running the workflow on pushes to `main`.
- Making the check required for merging, a repository setting.

## Open questions

1. **Where are tasks stored?** (a) `tasks.json` in the current folder. (b) A fixed file in the user's data folder. (c) Option (a), plus a `TASKS_FILE` environment variable that overrides it. *Recommended: (a). Question 8 keeps the file out of commits.*
2. **How is the tool run?** (a) As a package with a `tasks` command, run as `uv run tasks add …`. (b) As a single script, run as `python tasks.py add …`. *Recommended: (a).*
3. **What do `done` and `list` do?** (a) `done` marks a task done and keeps it, and `list` shows every task with `[ ]` or `[x]`. (b) `done` marks a task done, and `list` shows only open tasks. (c) `done` removes the task. *Recommended: (a).*
4. **Marking a task done that is already done:** (a) the command succeeds and says so. (b) It is an error. *Recommended: (a), so repeating it is harmless.*
5. **Which Python versions?** (a) 3.14 and later, declared as `requires-python = ">=3.14"` and tested in CI on 3.14 only, the version this project's Micaco setup installs. (b) 3.12 and later, tested on 3.12 to 3.15. *Recommended: (a), one CI job.*
6. **Does the README keep the line "A small demo project for Micaco"?** (a) Yes, under the title, followed by the task list docs. (b) No, the README covers only the task list. *Recommended: (a).*
7. **What is the time budget for pull request tests?** (a) 1 minute for the pytest run, recorded in the testing principles. (b) No budget yet, with the testing principles saying so. *Recommended: (a). A budget catches slow tests early.*
8. **`uv run tasks` works only inside the repository, so `tasks.json` lands in the checkout, where it could be committed and published.** (a) Add `tasks.json` to `.gitignore`. (b) Leave it, and say so in the README. *Recommended: (a).*
9. **Task text with a newline or a terminal control character breaks the one-line `list` format.** (a) `add` refuses such text, and `list` escapes it when it comes from an edited file. (b) `list` always escapes it. (c) Accept it as it is. *Recommended: (a).*
10. **Should the CI Python version be pinned?** (a) Pin the minor version with `.python-version` set to `3.14`, letting patch releases, which carry security fixes, in. (b) Pin the patch version, `3.14.10`, as Micaco's setup does. *Recommended: (a).*
11. **Should CI check the workflow rules?** (a) Yes: the workflow also runs zizmor, at a pinned version, which flags unpinned actions, broad permissions and kept credentials. actionlint was considered, but it checks syntax, not these rules. (b) No: the rules rest on the secure development principles and review. *Recommended: (a), as the policy says to automate checks a tool can do.*

**Assumptions,** stated in the specification's requirements: how `add` forms the task text, task numbering, exit statuses and the 10-minute job timeout.
