import json
import os
import shlex
from pathlib import Path

import pytest

from tasks import main


@pytest.fixture
def run(tmp_path, monkeypatch, capsys):
    monkeypatch.chdir(tmp_path)

    def invoke(*args, status=0):
        before = {p: p.read_bytes() for p in Path.cwd().iterdir()}
        try:
            result = main(args)
        except SystemExit as exc:
            result = exc.code
        out, err = capsys.readouterr()
        assert result == status
        assert bool(err) == bool(status)
        if status:
            assert not out
            assert before == {p: p.read_bytes() for p in Path.cwd().iterdir()}
        return err or out

    return invoke


data = Path("tasks.json")


def test_lifecycle(run):
    assert run("list") == "No tasks.\n"
    assert not data.exists()
    assert run("add", "Buy", "milk") == "1\n"
    assert run("add", "Call", "Ana") == "2\n"
    assert run("list") == "1 [ ] Buy milk\n2 [ ] Call Ana\n2 open\n"
    run("done", "7", status=1)
    assert run("done", "1") == ""
    assert run("list") == "1 [x] Buy milk\n2 [ ] Call Ana\n1 open\n"
    before = data.read_bytes()
    assert "already" in run("done", "1").lower()
    assert data.read_bytes() == before
    run("done", "2")
    assert run("list") == "1 [x] Buy milk\n2 [x] Call Ana\n0 open\n"


def test_readme(run):
    readme = Path(__file__).parents[1] / "README.md"
    listings = 0
    for block in readme.read_text().split("```console\n")[1:]:
        transcript = block.split("```", 1)[0]
        for example in transcript.split("$ uv run tasks ")[1:]:
            command, _, expected = example.partition("\n")
            args = shlex.split(command)
            output = run(*args)
            if args == ["list"]:
                listings += 1
                assert output == expected
    assert listings, "README must demonstrate tasks list"


def test_edited_list(run):
    data.write_text(json.dumps({"tasks": [
        {"id": 5, "text": "a\n\x1b", "done": False},
        {"id": 2, "text": "é", "done": True},
    ]}))
    assert run("list") == "2 [x] é\n5 [ ] a\\n\\x1b\n1 open\n"
    assert run("add", "six") == "6\n"
    assert json.loads(data.read_bytes())["tasks"][-1] == {
        "id": 6, "text": "six", "done": False
    }


def test_invalid_arguments(run):
    for text in ("", "  ", "a\nb", "\x1b", "a\x85"):
        run("add", text, status=1)
    run("add", status=2)
    run("done", "abc", status=2)


task = {"id": 1, "text": "x", "done": False}


@pytest.mark.parametrize("raw", [
    b"not json", b"\xff", b"{}", b'{"tasks":{}}',
    *(json.dumps({"tasks": rows}).encode() for rows in (
        [task, task], [task | {"id": 0}], [task | {"id": True}],
        [task | {"id": 1.0}], [task | {"done": 0}], [task | {"text": None}],
    )),
])
def test_unreadable(run, raw):
    data.write_bytes(raw)
    for args in (("list",), ("add", "new"), ("done", "1")):
        assert run(*args, status=1) == "Unreadable tasks.json\n"


def test_save_failures(run, monkeypatch):
    run("add", "original")

    def partial_write(obj, stream, **kwargs):
        stream.write("{")
        raise OSError("disk full")

    with monkeypatch.context() as patch:
        patch.setattr(json, "dump", partial_write)
        run("add", "another", status=1)

    def fail_replace(src, dst):
        raise OSError("rename failed")

    monkeypatch.setattr(os, "replace", fail_replace)
    run("done", "1", status=1)


def test_sync_before_replace(run, monkeypatch):
    events = []
    sync, replace = os.fsync, os.replace

    def record_sync(fd):
        sync(fd)
        events.append(("sync", os.fstat(fd).st_ino))

    def record_replace(src, dst):
        assert Path(src).resolve().parent == Path.cwd()
        events.append(("replace", os.stat(src).st_ino))
        replace(src, dst)

    monkeypatch.setattr(os, "fsync", record_sync)
    monkeypatch.setattr(os, "replace", record_replace)
    run("add", "saved")
    inode = data.stat().st_ino
    assert events == [("sync", inode), ("replace", inode)]


def test_reject_link_to_another_file(run, tmp_path):
    other = tmp_path / "private.json"
    other.write_text(json.dumps({"tasks": [task]}))
    data.symlink_to(other)
    run("list", status=1)
    run("add", "new", status=1)
    assert data.is_symlink()
