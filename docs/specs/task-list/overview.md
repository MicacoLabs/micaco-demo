# Add a command-line task list

Terms are defined in [the glossary](../../glossary.md). Tier: Full SDD. The README is published, one of [the SDD policy's cases](../../sdd-policy.md#this-projects-cases), and the new workflow changes what a build trusts. Engineering detail is in [the specification](spec.md).

## Problem and outcome

The demo has no software, and its README still shows a trial hero whose image files were already deleted, so its pictures are broken. Success means a visitor can read the README, add tasks, list them and mark them done from a terminal, and every pull request runs the tests automatically.

## Decision

The owner chose each option marked below in [their answers](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119240571), in each case the recommended one.

- **The tool:** a Python package with a `tasks` command, run as `uv run tasks add …` (chosen). It uses only the standard library (`argparse`, `json`). Click and Typer were considered, but three commands don't justify a dependency. uv manages the project with a committed `uv.lock`, as the repository already uses uv, and pytest runs the tests.
- **Python** (chosen): 3.14 and later, the version Micaco's setup installs. CI tests only 3.14, which keeps CI to one job. The CI pin is the minor version, 3.14, which lets in patch releases, since they carry security fixes. The answer chose a `.python-version` file for it; question 13 asks whether to keep the pin to the workflow instead.
- **Commands** (chosen): `done` marks a task done and keeps it, and `list` shows every task with `[ ]` or `[x]`. Marking a done task again succeeds and says so, so repeating it is harmless.
- **Storage** (chosen): `tasks.json` in the current folder, the simplest option. The README sets the tool up with `uv sync` inside the repository, so `tasks.json` and its temporary file are in `.gitignore`. This stops someone's own tasks from being committed and published.
- **Task text** (chosen): `add` refuses text with a newline or control character, and `list` escapes any that an edited file contains. This stops text from breaking the one-line format or sending commands to the terminal.
- **Safe saving:** each save writes a temporary file, flushes it to disk and renames it over the old one, so a crash mid-save can't truncate the list. Power loss on macOS is question 15. An unreadable file is reported and never overwritten, so a damaged file isn't silently replaced.
- **The workflow:** GitHub Actions, as requested, runs pytest on each pull request, using `actions/checkout` and `astral-sh/setup-uv`. Each control names what it stops:
  - `pull_request`, not `pull_request_target`: fork code never runs with a write token or secrets.
  - A `contents: read` token: a compromised test or dependency can't push.
  - Checkout keeps no credentials: the token isn't left on the runner's disk, where a test could read and leak it.
  - Actions pinned to full commit SHAs, and fixed uv and zizmor versions: a moved tag or a new release can't change the build unreviewed.
  - `uv sync --locked`: unreviewed dependency versions aren't installed.
  - A job timeout: a hanging test can't use up runner minutes.
  - zizmor (chosen), version 1.20 or later, the first that flags `actions/*` pinned to a tag by default, runs without a token and checks the workflows on each pull request. A later edit that adds a `pull_request_target` trigger, drops the token's permissions block or grants `contents: write`, keeps checkout credentials or pins an action to a tag then fails CI. An edit that removes the `pull_request` trigger stops the check from running at all, so review alone keeps that one. The other controls are kept by the rules in the secure development principles. actionlint was considered, but it checks syntax, not these rules.
- **Test budget** (chosen): the pytest run on a pull request takes under 1 minute, so slow tests are caught early.
- **The README** keeps its title and the line "A small demo project for Micaco" (chosen), followed by the tool, its commands and the tests. The `docs/media` files are already gone from `main`.
- **Living documents:** the README describes the tool. [The secure development principles](../../secure-development.md) gain every workflow rule above, so later work follows them. zizmor is a second layer for the four it checks, kept because a rule in a document can be missed in review. [The testing principles](../../testing.md) gain the test budget.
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

Numbered after the first eleven, which are answered.

12. **How is the flush to disk before the rename kept?** A later edit that drops it would fail no test. (a) A test records the calls and checks that the flush comes before the rename. It tests internal structure, which the testing principles allow only for a contract, so it is kept as a safety rule's check. (b) A code comment states the rule, and only review keeps it. *Recommended: (a), as a check beats a rule a reviewer must remember.*
13. **How far does the Python 3.14 pin reach?** A `.python-version` of `3.14` also makes local `uv run` use 3.14 when a later Python is installed. (a) Keep `.python-version`, and say it sets local runs too. (b) Pin 3.14 only in the workflow, through setup-uv's `python-version` input, so local runs use any Python 3.14 or later. *Recommended: (b), as it matches "3.14 and later".*
14. **What about a task file with duplicate ids, ids below 1, or `true` as an id?** Python treats `true` as the number 1. With any of these, `done` and the next number are undefined. (a) Treat such a file as unreadable, like other malformed files. (b) Leave it undefined. *Recommended: (a).*
15. **On macOS, `fsync` doesn't force data onto the disk, so a power loss could still truncate the list.** (a) Narrow the claim to "a crash mid-save can't truncate the list". (b) Also use macOS's full flush (`F_FULLFSYNC`) where it is available. *Recommended: (a). A task list doesn't justify platform-specific code.*
16. **The check is advisory, because making it required is out of scope.** So a failing test or zizmor finding only shows as a red check a reviewer must notice. (a) Keep it out of scope, and say so in the README. (b) Bring the required check into scope, with the owner setting it after merge. *Recommended: (b), so the tests and zizmor actually block a merge.*

**Assumptions,** stated in the specification's requirements: how `add` forms the task text, task numbering, exit statuses and the 10-minute job timeout.
