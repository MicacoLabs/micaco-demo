import argparse
import json
import os
from pathlib import Path
import stat
import sys
import tempfile
import unicodedata


DATA = Path("tasks.json")


def load():
    try:
        if not stat.S_ISREG(DATA.lstat().st_mode):
            raise ValueError
        raw = DATA.read_text(encoding="utf-8")
    except FileNotFoundError:
        return []

    document = json.loads(raw)
    if not isinstance(document, dict) or document.keys() != {"tasks"}:
        raise ValueError
    rows = document["tasks"]
    if not isinstance(rows, list):
        raise ValueError
    seen = set()
    for row in rows:
        if (not isinstance(row, dict) or row.keys() != {"id", "text", "done"}
                or type(row["id"]) is not int or row["id"] < 1
                or row["id"] in seen or not isinstance(row["text"], str)
                or type(row["done"]) is not bool):
            raise ValueError
        row["text"].encode("utf-8")
        seen.add(row["id"])
    return sorted(rows, key=lambda row: row["id"])


def save(rows):
    temp = tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=".", prefix=".tasks-", suffix=".tmp",
        delete=False,
    )
    try:
        with temp:
            json.dump({"tasks": rows}, temp, ensure_ascii=False)
            temp.flush()
            os.fsync(temp.fileno())
        os.replace(temp.name, DATA)
    finally:
        Path(temp.name).unlink(missing_ok=True)


def control(char):
    return unicodedata.category(char) == "Cc"


def display(text):
    return "".join(ascii(c)[1:-1] if control(c) else c for c in text)


def execute(args, rows):
    if args.command == "list":
        if not rows:
            print("No tasks.")
            return
        for row in rows:
            mark = "x" if row["done"] else " "
            print(f"{row['id']} [{mark}] {display(row['text'])}")
        count = sum(not row["done"] for row in rows)
        noun = "task" if count == 1 else "tasks"
        print(f"{count} {noun} open")
    elif args.command == "add":
        text = " ".join(args.words)
        if not text.strip() or any(map(control, text)):
            raise ValueError("Provide nonblank text without control characters.")
        number = rows[-1]["id"] + 1 if rows else 1
        rows.append({"id": number, "text": text, "done": False})
        save(rows)
        print(number)
    else:
        task = next((row for row in rows if row["id"] == args.number), None)
        if task is None:
            raise ValueError(f"No task {args.number}.")
        if task["done"]:
            print(f"Task {args.number} is already done.")
        else:
            task["done"] = True
            save(rows)


def main(argv=None):
    parser = argparse.ArgumentParser(prog="tasks")
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("add").add_argument("words", nargs="+")
    commands.add_parser("list")
    commands.add_parser("done").add_argument("number", type=int)
    args = parser.parse_args(argv)
    try:
        rows = load()
    except (OSError, ValueError, RecursionError):
        print("Unreadable tasks.json", file=sys.stderr)
        return 1
    try:
        execute(args, rows)
    except (OSError, ValueError) as error:
        print(error, file=sys.stderr)
        return 1
    return 0
