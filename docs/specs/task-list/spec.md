# Command-line task list: specification

Terms are defined in [the glossary](../../glossary.md). This adds to [the overview](overview.md), which holds the decisions and their reasons. *(Assumption)* marks a requirement the owner's answers don't settle.

## Requirements and constraints

- R1. The tool is a Python package with a `tasks` command, run as `uv run tasks <command>`. It needs only the standard library at run time. It declares `requires-python = ">=3.14"`. The workflow pins Python 3.14 through setup-uv's `python-version` input, and the repository has no `.python-version`.
- R2. `tasks add <words…>` joins the words with single spaces *(assumption)*, saves an open task with the next number, one more than the highest so far, starting at 1 *(assumption)*, and prints that number. It refuses text that is empty, only whitespace, or contains a newline or other control character (Unicode category Cc).
- R3. `tasks list` prints one line per task, in number order, as `<number> [ ] <text>` or `<number> [x] <text>`. It prints each control character in the text as a backslash escape, such as `\n` or `\x1b`. With no tasks, it prints a line saying so.
- R4. `tasks done <number>` marks that task done. A number with no task is an error. Marking a task that is already done succeeds, says so and changes nothing.
- R5. Tasks are stored in `tasks.json` in the current folder, as UTF-8 JSON: `{"tasks": [{"id": <int>, "text": <str>, "done": <bool>}]}`. If the file is missing, the list is empty, and the first successful `add` creates it. `.gitignore` lists `tasks.json` and the temporary file's name pattern, without a leading slash.
- R6. A save writes a temporary file in the same folder, calls `os.fsync` on it and renames it over `tasks.json`, and removes the temporary file when the save fails. A file that is not valid JSON in R5's form, including one with duplicate ids, ids below 1 or a non-integer id such as `true`, is reported as unreadable and left unchanged.
- R7. Errors go to standard error, and nothing is saved on an error. Usage errors, as `argparse` reports them, exit with status 2, and all other errors with status 1 *(assumption)*.
- R8. `.github/workflows/tests.yml` runs on `pull_request` only, with workflow-level `permissions: contents: read`, and `timeout-minutes: 10` on its job *(assumption)*. It checks out with `persist-credentials: false`, pins every action to a full commit SHA, and pins the uv version. zizmor, 1.20 or later, is a development dependency locked in `uv.lock`. The job runs `uv sync --locked`, then `uv run pytest` on Python 3.14, and `uv run zizmor --offline` with no GitHub token on `.github/workflows/`.
- R9. `README.md` is replaced. Under its title, it keeps the line "A small demo project for Micaco". It then says what the tool does, how to set it up with `uv sync` in the repository, how to run its three commands and how to run the tests. It has no hero block and no reference to `docs/media`.
- R10. [The secure development principles](../../secure-development.md) gain the workflow rules: keep the tests workflow's `pull_request` trigger, and never run pull request code under `pull_request_target`; give tokens only the permissions they need; require explicit `persist-credentials: false` and reject explicit `true` in review because default zizmor can miss it; pin actions to full commit SHAs and tools to fixed versions, except Python, which is pinned to its minor version so patch releases with security fixes come in; install only from the committed lockfile; give every job a timeout; keep the zizmor step in the tests job, and keep workflows passing zizmor 1.20 or later with its default configuration, no zizmor configuration file and no `zizmor: ignore` comments; and keep the tests job a required status check on `main`.
- R11. [The testing principles](../../testing.md) record a 1-minute budget for the pytest run on pull requests.
- R12. After merge, the owner adds a branch ruleset or branch protection rule on `main` that requires the workflow's job check to pass before merging.

## Security and safety

- Task text is stored as a JSON string and printed with control characters escaped. It is never run, passed to a shell or used as a path.
- The tool reads and writes only `tasks.json` and its temporary file, and makes no network calls.

## Acceptance scenarios

- S1 (R2, R3). In an empty folder, `add Buy milk` and then `add Call Ana` print 1 and 2, and `list` prints `1 [ ] Buy milk` and `2 [ ] Call Ana`.
- S2 (R4, R3). After S1, `done 1` exits 0, and `list` shows task 1 as `[x]` and task 2 as `[ ]`. Running `done 1` again exits 0, says task 1 was already done and leaves the file unchanged.
- S3 (R4, R7). `done 7` with no task 7 exits 1, writes to standard error and leaves the file's bytes unchanged.
- S4 (R2, R7). `add "  "`, and `add` with text containing a newline or `\x1b`, exit 1 and create no file. `add` with no words and `done abc` exit 2.
- S5 (R3). With `tasks.json` holding a task whose text contains a newline and `\x1b`, `list` prints that task on one line with both escaped.
- S6 (R6, R7). With `tasks.json` holding `not json`, valid JSON in the wrong form, duplicate ids, an id of 0 or an id of `true`, every command exits 1, and the file's bytes are unchanged.
- S7 (R6, R7). When writing the temporary file fails partway, or the rename fails, the command exits 1, `tasks.json`'s bytes are unchanged, and no temporary file remains. A successful save calls `os.fsync` on the temporary file before renaming it.
- S8 (R3, R5). `list` in a folder with no `tasks.json` exits 0 and creates no file. In the repository, `git check-ignore` succeeds for `tasks.json`, `sub/tasks.json` and a name matching the temporary file's pattern.
- S9 (R1). After `uv sync --locked`, `uv run tasks list` runs the installed command, `uv tree --no-dev` shows no dependency, `uv tree` shows pytest and zizmor, and the repository has no `.python-version`.
- S10 (R8). The workflow's only trigger is `pull_request`. It sets R8's permissions, timeout and checkout option, pins every `uses:` to a 40-character commit SHA, pins uv's version, locks zizmor in `uv.lock`, runs `uv sync --locked`, and runs zizmor with no token set. Its run on this pull request's final commit passes, with pytest on Python 3.14 and zizmor reporting no finding, as the log shows. On separate local copies, default offline zizmor fails for each of four edits made individually. Add `pull_request_target`, remove workflow permissions, omit the checkout credential setting, or replace an action SHA with a tag. Review the checkout setting directly and reject explicit `true` even if zizmor passes.
- S11 (R9). The README renders with `gh api /markdown`, and has no `<picture>` and no `docs/media` link. Its commands work when run as written.
- S12 (R10, R11). The secure development principles contain R10's rules, and the testing principles contain the budget. The workflow run's pytest step takes less than 1 minute.
- S13 (R12). After merge, `gh api repos/MicacoLabs/micaco-demo/rules/branches/main` (for a ruleset) or `gh api repos/MicacoLabs/micaco-demo/branches/main/protection/required_status_checks` (for branch protection) lists a required status check with the workflow job's name.

## Validation approach

pytest tests call the program's entry point with arguments in a temporary folder. They check exit status, the saved file and the lines printed, which are the command's contract (S1–S8). S7 makes the write fail, then the rename. A test records the file-system calls and checks that `os.fsync` is called on the temporary file before the rename. S9 runs the installed command once as a subprocess, to check the real entry point. S10 to S12 are checked by reading the files and running the commands they name. S13 can only be checked after merge: the plan ends with that step for the owner, and its result is added to the pull request. The pull request records the commands, results and commit checked, including the test-first failures, as [the testing principles](../../testing.md) ask.

## Sources

- The owner's request, as the overview's Problem and outcome states it.
- [The owner's first answers](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119240571) to [the first questions](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119203061), and [the second answers](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119484157) to [the second questions](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119416655).
- [Owner’s decision on checkout review](https://github.com/MicacoLabs/micaco-demo/pull/3#issuecomment-8119787997).
- `git log origin/main -- docs/media`: the hero files were deleted in commit 3ed4188.
- `.micaco/install.sh`: Micaco's Mac setup installs Python 3.14.10.
- [GitHub's security hardening for Actions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions), on SHA pinning, token permissions and `pull_request_target`.
- [zizmor's audits](https://docs.zizmor.sh/audits/) and [release notes](https://docs.zizmor.sh/release-notes/), on what it flags and the 1.20 pinning default.
