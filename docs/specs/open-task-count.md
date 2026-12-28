# Show how many tasks are still open

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. It changes what `tasks list` prints, which is a change to behavior. The README is published, one of [the SDD policy's cases](../sdd-policy.md#this-projects-cases), but the README only describes the new output and decides nothing new about what is published. The list's output could be read as an interface others rely on, but nothing documents its format as stable and the package is not published, so no trigger applies.

## Problem and outcome

Someone using `tasks list` has to count the `[ ]` lines to know how much is left. Success means the listing ends with a line saying how many tasks are still open, so they can see it at a glance.

## Decision

- **The summary line:** after the task lines, `list` prints one line with the number of tasks not yet done. Its wording, and what it shows for an empty list, are open questions below.
- **Nothing else changes:** `add` and `done`, the stored file, error messages and exit statuses stay as they are. An unreadable file is reported as before, with no summary line.
- **Machinery:** no new script, check, workflow or dependency. The existing tests gain the new line.
- **Living documents:** the README's sentence on what the two listings show gains the summary line. This changes the earlier task list specification's rule for `list` output; that specification is not edited.
- **ADR:** none. A small edit undoes it, and no data depends on it.

## Examples

With "Buy milk" and "Call Ana" added and task 1 done, assuming the recommended wording:

```text
1 [x] Buy milk
2 [ ] Call Ana
1 open
```

- When every task is done, the last line is `0 open`.
- Failure case: when `tasks.json` is unreadable, `list` reports it, exits with status 1 and prints no summary line.

## Out of scope

- Counting done tasks, or a total, unless the owner picks that wording.
- A summary after `add` or `done`, and options to hide the line.

## Open questions

1. **Wording of the summary line,** for the example above.
   - A: `1 open` (recommended: short, and needs no singular and plural forms).
   - B: `1 of 2 open`, which also gives the total.
   - C: `Open tasks: 1`.
2. **An empty list.**
   - A: only `No tasks.`, as today (recommended: a count of zero adds nothing).
   - B: `No tasks.` followed by the summary line with 0.
3. **Checking the README's example.**
   - A: a pytest case runs the README's command sequence and compares the output it describes (recommended: the README cannot drift from the tool unnoticed, as the policy's automate rule prefers).
   - B: run the commands by hand once, as the earlier task list work did.

**Assumptions:** the summary goes to standard output, directly after the last task line with no blank line, and counts every task whose `done` is `false`.

## Requirements and constraints

- R1. When the list has at least one task, `tasks list` prints its task lines as now, then one summary line giving the number of tasks whose `done` is `false`, in the wording question 1 settles.
- R2. With no tasks, `tasks list` prints what question 2 settles.
- R3. `add`, `done`, the stored file, errors and exit statuses are unchanged. When the file is unreadable, `list` prints no summary line.
- R4. The README's description of the two listings in its example includes the summary line.

## Security and safety

The summary line holds only a number the tool computes, never task text, so it adds no new way to send control characters to the terminal.

## Acceptance scenarios

- S1 (R1). In an empty folder, after `add Buy milk` and `add Call Ana`, `list` prints the two task lines and then the summary line for 2.
- S2 (R1). After `done 1`, `list` prints the summary line for 1. After `done 2`, it prints the summary line for 0.
- S3 (R2). In a folder with no `tasks.json`, `list` exits 0, prints what question 2 settles and creates no file.
- S4 (R3). With `tasks.json` holding `not json`, `list` exits 1, prints only the unreadable message to standard error and leaves the file unchanged.
- S5 (R4). Running the README's commands as written prints what it says.

## Validation approach

The existing pytest tests call the program's entry point in a temporary folder and compare its exact output, which is the command's contract. They gain the summary line for S1 and S2, and are shown to fail before the change. The empty-list check asserts the exact output question 2 settles; it is shown to fail first only if that output changes. The existing unreadable-file tests already show S4. S5 is checked as question 3 settles.

## Sources

- The owner's request: "show how many tasks are still open at the end of list".
- `src/tasks/__init__.py`, `tests/test_tasks.py` and `README.md` on `main`, for today's `list` output and its description.
- The task list specification in `docs/specs/task-list/`, for the current rules.
