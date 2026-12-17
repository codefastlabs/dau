"""Normalize a downloaded word list: NFC, original order, duplicates and blank lines dropped.

Usage: python3 -I word_lists.py INPUT OUTPUT
Prints "lines_in nfc_changed blank unique" on one line. Called by fetch-word-lists.sh; reads text only.
"""
import sys
import unicodedata


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: word_lists.py INPUT OUTPUT", file=sys.stderr)
        return 2
    with open(sys.argv[1], encoding="utf-8", newline="") as f:
        text = f.read()
    lines = text.split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    changed = 0
    blank = 0
    seen: dict[str, None] = {}
    for line in lines:
        norm = unicodedata.normalize("NFC", line)
        if norm != line:
            changed += 1
        if norm == "":
            blank += 1
            continue
        seen.setdefault(norm, None)
    with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as f:
        for line in seen:
            f.write(line + "\n")
    print(len(lines), changed, blank, len(seen))
    return 0


if __name__ == "__main__":
    sys.exit(main())
