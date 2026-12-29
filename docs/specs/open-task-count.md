# Show how many tasks are still open at the end of the list

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. The change alters what `tasks list` prints, which is a change to behavior. It also updates the published README, one of [the SDD policy's cases](../sdd-policy.md#this-projects-cases), but decides nothing new about what is published. No documented interface promises the output's format to a program, so no commitment others rely on breaks *(assumption)*.

## Problem and outcome

Someone using `tasks list` has to count the `[ ]` lines to know how much is left to do. Success means the listing ends with one line that says how many tasks are still open, meaning not yet marked done, and nothing else about the tool changes.

## Decision

- **Where:** `list` prints the count as its last line, after the task lines, with no blank line between them *(assumption)*. Only `list` changes. `add` and `done` print what they print today.
- **Wording and the empty list:** see the open questions.
- **How it is counted:** from the list already loaded. Nothing is stored, so `tasks.json` keeps its format.
- **Machinery:** no new script, check, workflow or dependency. The existing tests gain the new line.
- **Living documents:** the README describes the listing's output, so the same pull request updates its example to show the count. The change adds no lasting rule.
- **ADR:** none. A small edit undoes the change, and nothing depends on it.

## Examples

With the recommended answers:

- After `tasks add Buy milk` and `tasks add Call Ana`, `tasks list` prints `1 [ ] Buy milk`, `2 [ ] Call Ana` and then `2 tasks open`.
- After `tasks done 1`, it prints `1 [x] Buy milk`, `2 [ ] Call Ana` and `1 task open`. After `tasks done 2`, its last line is `0 tasks open`.
- With no tasks, it prints only `No tasks.`
- Failure case: when `tasks.json` is unreadable, `list` reports it and exits with an error, as today, and prints no count.

## Out of scope

- Counting done tasks, or showing the count after `add` or `done`.
- A machine-readable output format or an option to hide the line.

## Open questions

1. **Wording of the count line.** (a) `2 tasks open`, `1 task open`, `0 tasks open`; (b) `Open: 2`, which needs no plural; (c) `2 of 3 tasks open`, which also gives the total. Recommendation: (a), the plainest sentence.
2. **The empty list.** (a) print only `No tasks.`, as today; (b) print `No tasks.` and then the count line for 0, in the wording question 1 settles. Recommendation: (a), since the count adds nothing when there are no tasks.
3. **Checking the README example.** (a) check it once by hand, recorded in the pull request; (b) add a test that runs the README's commands, so the example cannot drift. Recommendation: (a), since the tests already pin the same lines and (b) adds a test that parses the README.
4. **A glossary entry for "open task".** (a) none, since "open, meaning not yet marked done" is plain English said once here; (b) add one to the glossary. Recommendation: (a).

## Requirements and constraints

- R1. When the list has at least one task, `tasks list` prints the task lines as today, then one line with the number of tasks whose `done` is false, in the wording question 1 settles. That line is the last line of standard output.
- R2. When the list has no tasks, `tasks list` prints what question 2 settles.
- R3. `add`, `done`, error handling, exit statuses and the `tasks.json` format do not change. When `tasks.json` is unreadable, `list` prints nothing to standard output.
- R4. The README's listing example shows each listing's full output, count line included.

## Security and safety

The count line contains only a number and fixed words, never task text, so it needs no escaping. The change reads no new file and writes nothing.

## Acceptance scenarios

- S1 (R1). With two open tasks, `list` exits 0 and prints the two task lines and then the count line for 2.
- S2 (R1). With one of two tasks done, the last line is the count for 1. With both done, it is the count for 0.
- S3 (R2). In a folder with no `tasks.json`, `list` exits 0, prints what question 2 settles and creates no file.
- S4 (R3). The existing tests for `add`, `done`, invalid arguments and unreadable files pass unchanged. An unreadable file makes `list` exit 1 with nothing on standard output.
- S5 (R4). Each listing the README shows matches what `uv run tasks list` prints when its commands are run as written.

## Validation approach

The pytest tests in `tests/test_tasks.py` call the entry point in a temporary folder and compare the printed lines, which are the command's contract (S1 to S4). The lifecycle test and the edited-list test gain the count line and fail before the change. The lifecycle test also marks task 2 done and checks that the last line is the count for 0. Its first `list`, in a folder with no `tasks.json`, asserts its exact output, as question 2 settles. The existing fixture already checks that an error prints nothing to standard output. S5 is checked, as question 3 settles, by running the README's commands in an empty folder and comparing the output, recorded in the pull request.

## Sources

- The owner's request: "show how many tasks are still open at the end of list".
- `src/tasks/__init__.py` and `tests/test_tasks.py` on `main`, for today's `list` output and tests.
- `README.md` on `main`, for the listing example.
