# micaco-demo
A small demo project for Micaco

Use `tasks` to keep a numbered task list in the current folder. With
[uv](https://docs.astral.sh/uv/) and Python 3.14 or later, run these
commands from the repository root to try it with an empty list.

Adding a task prints its number. Use that number with `done`. Each
nonempty listing ends with the number of open tasks. An empty list
prints only `No tasks.`.

```console
$ uv sync
$ uv run tasks add Buy milk
1
$ uv run tasks list
1 [ ] Buy milk
1 open
$ uv run tasks done 1
$ uv run tasks list
1 [x] Buy milk
0 open
```

Marking the same task done again leaves the list unchanged.

Tasks stay in a local UTF-8 file named `tasks.json`. Git ignores it and
temporary saves. Use a regular file and run one command at a time to
avoid losing updates. If the file is unreadable, repair it before retrying.

Run the tests from the repository root.

```sh
uv run pytest
```
