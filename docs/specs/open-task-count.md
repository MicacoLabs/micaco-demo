# Show how many tasks are still open at the end of the list

Terms are defined in [the glossary](../glossary.md). Tier: Light SDD. The change alters what `tasks list` prints, which is a change to behavior. It also updates the published README, one of [the SDD policy's cases](../sdd-policy.md#this-projects-cases), but decides nothing new about what is published. No documented interface promises the output's format to a program, so no commitment others rely on breaks *(assumption)*.

## Problem and outcome

Someone using `tasks list` has to count the `[ ]` lines to know how much is left to do. Success means the listing ends with one line that says how many tasks are still open, meaning not yet marked done, and nothing else about the tool changes.

## Decision

The wording, the empty list, the README check and the glossary follow [the owner's answers](https://github.com/MicacoLabs/micaco-demo/pull/6#issuecomment-8195018658), in each case the recommended option.

- **Where:** `list` prints the count as its last line, after the task lines, with no blank line between them *(assumption)*. Only `list` changes. `add` and `done` print what they print today.
- **Wording:** `2 tasks open`, `1 task open` for one, and `0 tasks open` when every task is done, so the line reads as plain English.
- **An empty list** still prints only `No tasks.`, since a count adds nothing when there are no tasks.
- **How it is counted:** from the list already loaded. Nothing is stored, so `tasks.json` keeps its format.
- **Machinery:** no new script, check, workflow or dependency. The existing tests gain the new line. The README example is checked once by hand, the owner's deliberate choice, since the tests already pin the same lines.
- **Living documents:** the README describes the listing's output, so the same pull request updates its example to show the count. The change adds no lasting rule. "Open" is plain English, defined once above, so the glossary gains no entry.
- **ADR:** none. A small edit undoes the change, and nothing depends on it.

## Examples

- After `tasks add Buy milk` and `tasks add Call Ana`, `tasks list` prints `1 [ ] Buy milk`, `2 [ ] Call Ana` and then `2 tasks open`.
- After `tasks done 1`, it prints `1 [x] Buy milk`, `2 [ ] Call Ana` and `1 task open`. After `tasks done 2`, its last line is `0 tasks open`.
- With no tasks, it prints only `No tasks.`
- Failure case: when `tasks.json` is unreadable, `list` reports it and exits with an error, as today, and prints no count.

## Out of scope

- Counting done tasks, or showing the count after `add` or `done`.
- A machine-readable output format or an option to hide the line.

## Open questions

None.

## Requirements and constraints

- R1. When the list has at least one task, `tasks list` prints the task lines as today, then one line with the number of tasks whose `done` is false: `<n> tasks open`, or `1 task open` when the number is 1. That line is the last line of standard output.
- R2. When the list has no tasks, `tasks list` prints only `No tasks.`, as today.
- R3. `add`, `done`, error handling, exit statuses and the `tasks.json` format do not change. When `tasks.json` is unreadable, `list` prints nothing to standard output.
- R4. The README's listing example shows each listing's full output, count line included.

## Security and safety

The count line contains only a number and fixed words, never task text, so it needs no escaping. The change reads no new file and writes nothing.

## Acceptance scenarios

- S1 (R1). With two open tasks, `list` exits 0 and prints the two task lines and then `2 tasks open`.
- S2 (R1). With one of two tasks done, the last line is `1 task open`. With both done, it is `0 tasks open`.
- S3 (R2). In a folder with no `tasks.json`, `list` exits 0, prints only `No tasks.` and creates no file.
- S4 (R3). The existing tests for `add`, `done`, invalid arguments and unreadable files still pass; only their `list` assertions change. An unreadable file makes `list` exit 1 with nothing on standard output.
- S5 (R4). Each listing the README shows matches what `uv run tasks list` prints when its commands are run as written.

## Validation approach

The pytest tests in `tests/test_tasks.py` call the entry point in a temporary folder and compare the printed lines, which are the command's contract (S1 to S4). The lifecycle test and the edited-list test gain the count line and fail before the change. The lifecycle test also marks task 2 done and checks that the last line is `0 tasks open`. It also asserts that `done 1` and `done 2` print nothing. Its first `list`, in a folder with no `tasks.json`, asserts that it prints exactly `No tasks.`. The existing fixture already checks that an error prints nothing to standard output. S5 is checked by hand, by running the README's commands as written, from the repository root with no `tasks.json` and comparing the output, recorded in the pull request.

## Sources

- The owner's request: "show how many tasks are still open at the end of list".
- [The owner's answers](https://github.com/MicacoLabs/micaco-demo/pull/6#issuecomment-8195018658) to [the questions](https://github.com/MicacoLabs/micaco-demo/pull/6#issuecomment-8194986928).
- `src/tasks/__init__.py` and `tests/test_tasks.py` on `main`, for today's `list` output and tests.
- `README.md` on `main`, for the listing example.
