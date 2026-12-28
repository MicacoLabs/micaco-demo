# Show how many tasks are still open

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. It changes what `tasks list` prints, which is a change to behavior. The README is published, one of [the SDD policy's cases](../sdd-policy.md#this-projects-cases), but the README only describes the new output and decides nothing new about what is published. The list's exact output is the tests' contract, but no one outside this repository is known to rely on it and the package is not published, so no trigger applies. The owner [kept Light SDD](https://github.com/MicacoLabs/micaco-demo/pull/4#issuecomment-8164229427) for these reasons.

## Problem and outcome

Someone using `tasks list` has to count the `[ ]` lines to know how much is left. Success means the listing ends with a line saying how many tasks are still open, so they can see it at a glance.

## Decision

The owner chose each recommended option in [their answers](https://github.com/MicacoLabs/micaco-demo/pull/4#issuecomment-8164153964).

- **The summary line:** after the task lines, `list` prints `<n> open`, where `<n>` is the number of tasks not yet done. It is short and needs no singular and plural forms (chosen).
- **An empty list** still prints only `No tasks.`, since a count of zero adds nothing there (chosen).
- **Nothing else changes:** `add` and `done`, the stored file, error messages and exit statuses stay as they are. An unreadable file is reported as before, with no summary line.
- **The README's example is tested** (chosen): a pytest case runs the README's `tasks` commands and compares the listings it shows, so the README can't drift from the tool without a test failing. The README therefore shows each listing's full output, not a description of it. pytest's doctest support was considered, but it runs Python examples, not shell commands, and a shell-transcript tester such as cram would add a dependency for one test.
- **Machinery:** no new script, check, workflow or dependency. The existing tests gain the new line, and the README test is a new test.
- **Living documents:** the README shows the summary line in both listings of its example. This changes the earlier task list specification's rule for `list` output; that specification is not edited.
- **ADR:** none. A small edit undoes it, and no data depends on it.

## Examples

With "Buy milk" and "Call Ana" added and task 1 done:

```text
1 [x] Buy milk
2 [ ] Call Ana
1 open
```

- When every task is done, the last line is `0 open`.
- Failure case: when `tasks.json` is unreadable, `list` reports it, exits with status 1 and prints no summary line.

## Out of scope

- Counting done tasks, or a total.
- A summary after `add` or `done`, and options to hide the line.

## Open questions

None.

**Assumption:** the summary goes to standard output, directly after the last task line with no blank line.

## Requirements and constraints

- R1. When the list has at least one task, `tasks list` prints its task lines as now, then one summary line giving the number of tasks whose `done` is `false`, as `<n> open`.
- R2. With no tasks, `tasks list` prints only `No tasks.`, as now.
- R3. `add`, `done`, the stored file, errors and exit statuses are unchanged. When the file is unreadable, `list` prints no summary line.
- R4. The README's example shows the output of each listing it runs, including the summary line, and a pytest case runs that example's `tasks` commands, in order, in an empty temporary folder through the program's entry point, and checks each listing prints exactly what the README shows, and fails when it finds no `tasks` command or no listing in the README.

## Security and safety

The summary line holds only a number the tool computes, never task text, so it adds no new way to send control characters to the terminal.

## Acceptance scenarios

- S1 (R1). In an empty folder, after `add Buy milk` and `add Call Ana`, `list` prints the two task lines and then `2 open`.
- S2 (R1). After `done 1`, `list` ends with `1 open`. After `done 2`, it ends with `0 open`.
- S3 (R2). In a folder with no `tasks.json`, `list` exits 0, prints exactly `No tasks.` and creates no file.
- S4 (R3). With `tasks.json` holding `not json`, `list` exits 1, prints only the unreadable message to standard error and leaves the file unchanged.
- S5 (R3). `add Buy milk` in an empty folder prints exactly `1`, and `done 1` prints nothing.
- S6 (R4). The README test passes, and fails when a listing the README shows differs from what the tool prints, such as one without its summary line, or when the README shows no listing.

## Validation approach

The existing pytest tests call the program's entry point in a temporary folder and compare its exact output, which is the command's contract. Each that compares a listing gains the summary line, including the edited-file listing, for S1 and S2, and a `done 2` step followed by a listing that ends `0 open`, and are shown to fail before the change. The existing `add` assertion already shows the first half of S5; the `done 1` step gains an assertion that it prints nothing. The empty-list check is tightened to assert exactly `No tasks.`; since that output does not change, it passes before and after. The existing unreadable-file tests already show S4. The README test shows S6. It is shown to fail once the README shows the summary line and before the tool prints it.

## Sources

- The owner's request: "show how many tasks are still open at the end of list".
- `src/tasks/__init__.py`, `tests/test_tasks.py` and `README.md` on `main`, for today's `list` output and its description.
- [The owner's answers](https://github.com/MicacoLabs/micaco-demo/pull/4#issuecomment-8164153964) to [the questions](https://github.com/MicacoLabs/micaco-demo/pull/4#issuecomment-8164132984), and [their answer on the tier](https://github.com/MicacoLabs/micaco-demo/pull/4#issuecomment-8164229427) to [the tier question](https://github.com/MicacoLabs/micaco-demo/pull/4#issuecomment-8164216301).
- The task list specification in `docs/specs/task-list/`, for the current rules.
