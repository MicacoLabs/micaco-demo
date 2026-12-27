# Add a command-line task list

Terms are defined in [the glossary](../../glossary.md). Tier: Full SDD. The README is published, one of [the SDD policy's cases](../../sdd-policy.md#this-projects-cases), and the new workflow changes what a build trusts. Engineering detail is in [the specification](spec.md).

## Problem and outcome

The demo has no software, and its README still shows a trial hero whose image files were already deleted, so its pictures are broken. Success means a visitor can read the README, add tasks, list them and mark them done from a terminal, and every pull request runs the tests automatically.

## Decision

The owner chose each option marked "chosen" below in [their first answers](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119240571) and [their second answers](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119484157), in each case the recommended one.

- **The tool:** a Python package with a `tasks` command, run as `uv run tasks add …` (chosen). It uses only the standard library (`argparse`, `json`). Click and Typer were considered, but three commands don't justify a dependency. uv manages the project with a committed `uv.lock`, as the repository already uses uv, and pytest runs the tests.
- **Python** (chosen): 3.14 and later, the version Micaco's setup installs. CI tests only 3.14, which keeps CI to one job. The pin is the minor version, 3.14, which lets in patch releases, since they carry security fixes. It sits only in the workflow, not in a `.python-version` file (chosen), so local runs use any Python 3.14 or later.
- **Commands** (chosen): `done` marks a task done and keeps it, and `list` shows every task with `[ ]` or `[x]`. Marking a done task again succeeds and says so, so repeating it is harmless.
- **Storage** (chosen): `tasks.json` in the current folder, the simplest option. The README sets the tool up with `uv sync` inside the repository, so `tasks.json` and its temporary file are in `.gitignore`. This stops someone's own tasks from being committed and published.
- **Task text** (chosen): `add` refuses text with a newline or control character, and `list` escapes any that an edited file contains. This stops text from breaking the one-line format or sending commands to the terminal.
- **Safe saving:** each save writes a temporary file, calls `fsync` on it and renames it over the old one, so a crash mid-save can't truncate the list. This claims nothing about power loss on macOS, where `fsync` doesn't force data onto the disk; a task list doesn't justify platform-specific code (chosen). A test checks that `fsync` comes before the rename (chosen), so a later edit can't drop it unnoticed. It tests internal structure, which the testing principles allow only for a contract. This is a deliberate exception for this one safety rule, because no test of behaviour can show the `fsync`. A file that is unreadable, including one with duplicate ids, ids below 1 or `true` as an id (chosen), is reported and never overwritten, so a damaged file isn't silently replaced.
- **The workflow:** GitHub Actions, as requested, runs pytest on each pull request, using `actions/checkout` and `astral-sh/setup-uv`. setup-uv is Astral's own action for installing a pinned uv and Python; uv's shell installer was considered, but it adds an unpinned download script. Each control names what it stops:
  - `pull_request`, not `pull_request_target`: fork code never runs with a write token or secrets.
  - A `contents: read` token: a compromised test or dependency can't push.
  - Checkout keeps no credentials: the token isn't left on the runner's disk, where a test could read and leak it.
  - Actions pinned to full commit SHAs, and fixed uv and zizmor versions: a moved tag or a new release can't change the build unreviewed.
  - `uv sync --locked`: unreviewed dependency versions aren't installed.
  - A job timeout: a hanging test can't use up runner minutes.
  - zizmor (chosen), version 1.20 or later, the first that flags `actions/*` pinned to a tag by default, runs from the lockfile as a development dependency, without a token, so a compromised zizmor release holds no credential to misuse, and only its offline audits run. It checks the workflows on each pull request. A later edit that adds a `pull_request_target` trigger, drops the token's permissions block, omits the checkout credential setting or pins an action to a tag then fails CI, unless the same edit weakens, removes or silences the zizmor step, which the secure development principles forbid. The [owner kept the default settings](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119787997) and limited the automated guarantee to what zizmor detects. Version 1.33.1 misses explicit `persist-credentials: true` and `contents: write`. Reviewers must reject both. An edit that removes the `pull_request` trigger stops the check from running, which the required check below turns into a blocked merge. The other controls are kept by the rules in the secure development principles. actionlint was considered, but it checks syntax, not these rules.
- **A required check** (chosen): after merge, the owner makes the workflow's job a required status check on `main`, so a failing or missing test or zizmor run blocks the merge, rather than relying on a reviewer to notice a red check. A repository admin can still bypass it.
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

## Open questions

None.

**Assumptions,** stated in the specification's requirements: how `add` forms the task text, task numbering, exit statuses and the 10-minute job timeout.
