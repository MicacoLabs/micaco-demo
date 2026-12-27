# Command-line task list: specification

Terms are defined in [the glossary](../../glossary.md). This adds to [the overview](overview.md), which holds the decisions and their reasons. *(Pending question N)* marks a requirement that follows that open question's recommended option.

## Requirements and constraints

- R1. The tool is a Python package with a `tasks` command, run as `uv run tasks <command>` *(pending question 2)*. It needs only the standard library at run time and declares `requires-python = ">=3.14"` *(pending question 5)*.
- R2. `tasks add <words…>` joins the words with single spaces, saves an open task with the next number, one more than the highest so far, starting at 1, and prints that number. *(Assumption.)* Text that is empty or only whitespace is refused.
- R3. `tasks list` prints one line per task, in number order, as `<number> [ ] <text>` or `<number> [x] <text>` *(pending question 3)*. With no tasks, it prints a line saying so.
- R4. `tasks done <number>` marks that task done. A number with no task is an error. Marking a task that is already done succeeds, says so and changes nothing *(pending question 4)*.
- R5. Tasks are stored in `tasks.json` in the current folder *(pending question 1)*, as UTF-8 JSON: `{"tasks": [{"id": <int>, "text": <str>, "done": <bool>}]}`. If the file is missing, the list is empty, and the first successful `add` creates it.
- R6. A save writes a temporary file in the same folder, flushes it to disk with `os.fsync` and renames it over `tasks.json`. A file that is not valid JSON in R5's form is reported as unreadable and left unchanged.
- R7. Errors go to standard error, and nothing is saved on an error. Usage errors, as `argparse` reports them, exit with status 2, and all other errors with status 1. *(Assumption.)*
- R8. `.github/workflows/tests.yml` runs on `pull_request` only, with `permissions: contents: read` and `timeout-minutes: 10` *(assumption)*. It checks out with `persist-credentials: false`, pins every action to a full commit SHA and pins the uv version. It runs `uv sync --locked`, then `uv run pytest` on Python 3.14 *(pending question 5)*.
- R9. `README.md` is replaced. Under its title, it keeps the line "A small demo project for Micaco" *(pending question 6)*. It then says what the tool does, how to install it, how to run its three commands and how to run the tests. It has no hero block and no reference to `docs/media`.
- R10. [The secure development principles](../../secure-development.md) gain the overview's workflow rules: pin actions to full commit SHAs and tools to fixed versions, give tokens only the permissions they need, never run pull request code under `pull_request_target`, and install only from the committed lockfile, check out without keeping credentials, and give every job a timeout.
- R11. [The testing principles](../../testing.md) record a 1-minute budget for the pytest run on pull requests *(pending question 7)*.

## Security and safety

- Task text is stored as a JSON string and printed as text. It is never run, passed to a shell or used as a path.
- The tool reads and writes only `tasks.json` and its temporary file, and makes no network calls.
- The workflow holds no secrets and gets a read-only token, for fork pull requests too.

## Acceptance scenarios

- S1 (R2, R3). In an empty folder, `add Buy milk` and then `add Call Ana` print 1 and 2, and `list` prints `1 [ ] Buy milk` and `2 [ ] Call Ana`.
- S2 (R4, R3). After S1, `done 1` exits 0, and `list` shows task 1 as `[x]` and task 2 as `[ ]`. Running `done 1` again exits 0, says task 1 was already done and leaves the file unchanged.
- S3 (R4, R7). `done 7` with no task 7 exits 1, writes to standard error and leaves the file's bytes unchanged.
- S4 (R2, R7). `add "  "` exits 1, and no file is created. `add` with no words and `done abc` exit 2.
- S5 (R6, R7). With `tasks.json` holding `not json`, or valid JSON in the wrong form, every command exits 1, and the file's bytes are unchanged.
- S6 (R6, R7). When writing the temporary file fails partway, or the rename fails, the command exits 1, and `tasks.json`'s bytes are unchanged.
- S7 (R3, R5). `list` in a folder with no `tasks.json` exits 0 and creates no file.
- S8 (R1). After `uv sync --locked`, `uv run tasks list` runs the installed command, and `uv tree --no-dev` shows no dependency.
- S9 (R8). The workflow's only trigger is `pull_request`. It sets the permissions, timeout and checkout option of R8, pins every `uses:` to a 40-character commit SHA, pins uv's version, and runs `uv sync --locked` and then `uv run pytest` on Python 3.14, as the run's log shows. zizmor 1.20 or later, run once locally, reports no finding. This pull request's workflow run passes on its final commit.
- S10 (R9). The README renders with `gh api /markdown`, and has no `<picture>` and no `docs/media` link. Its commands work when run as written.
- S11 (R10, R11). The secure development principles contain R10's rules, and the testing principles contain the budget. The workflow run's pytest step takes less than the budget.

## Validation approach

pytest tests call the program's entry point with arguments in a temporary folder. They check exit status, the saved file and the lines printed, which are the command's contract (S1–S7). S6 makes the write fail, then the rename. The flush to disk is checked by reading the code, since no test can cut the power. S8 runs the installed command once as a subprocess, to check the real entry point. S9 to S11 are checked by reading the files and running the commands they name. The pull request records the commands, results and commit checked, including the test-first failures, as [the testing principles](../../testing.md) ask.

## Sources

- The owner's request in this session: a small Python command-line task list with `add`, `list` and `done`, pytest tests, a GitHub Actions workflow running them on each pull request, and a README replacing the trial one and its `docs/media` files.
- `git log origin/main -- docs/media`: the hero files were deleted in commit 3ed4188.
- `.micaco/install.sh`: Micaco's Mac setup installs Python 3.14.10.
- [GitHub's security hardening for Actions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions), on SHA pinning, token permissions and `pull_request_target`.
