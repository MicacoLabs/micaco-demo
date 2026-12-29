# micaco-demo
A small demo project for Micaco

Use `tasks` to keep a numbered task list in the current folder. With
[uv](https://docs.astral.sh/uv/) and Python 3.14 or later, run these
commands from the repository root to try it with an empty list.

```sh
uv sync
uv run tasks add Buy milk
uv run tasks list
uv run tasks done 1
uv run tasks list
```

Adding a task prints its number. Use that number with `done`.
Marking the same task done again leaves the list unchanged.

Each nonempty listing ends with the number of open tasks. The first
listing shows

```text
1 [ ] Buy milk
1 task open
```

After you mark the task done, the second listing shows

```text
1 [x] Buy milk
0 tasks open
```

An empty list prints only `No tasks.`.

Tasks stay in a local UTF-8 file named `tasks.json`. Git ignores it and
temporary saves. Use a regular file and run one command at a time to
avoid losing updates. If the file is unreadable, repair it before retrying.

Run the tests from the repository root.

```sh
uv run pytest
```
