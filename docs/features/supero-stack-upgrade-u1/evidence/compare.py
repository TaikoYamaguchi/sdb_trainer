"""Compare two saved HTTP captures without normalizing fields or ignoring routes."""

import argparse
import json
from pathlib import Path


def changes(before, after, path=""):
    if isinstance(before, dict) and isinstance(after, dict):
        for key in sorted(before.keys() | after.keys()):
            pointer = path + "/" + key.replace("~", "~0").replace("/", "~1")
            if key not in before:
                yield {"op": "add", "path": pointer, "value": after[key]}
            elif key not in after:
                yield {"op": "remove", "path": pointer, "old": before[key]}
            else:
                yield from changes(before[key], after[key], pointer)
    elif type(before) != type(after) or before != after:
        yield {"op": "replace", "path": path, "old": before, "value": after}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    args = parser.parse_args()
    print(
        json.dumps(
            list(
                changes(
                    json.loads(args.before.read_text()),
                    json.loads(args.after.read_text()),
                )
            ),
            ensure_ascii=False,
            indent=2,
        )
    )


if __name__ == "__main__":
    main()
