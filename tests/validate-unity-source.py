#!/usr/bin/env python3
"""Lightweight source sanity checks for the Unity project; not a C# compiler."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
UNITY = ROOT / "UnityProject" / "Assets"
errors = []
checked = 0

for path in UNITY.rglob("*.cs"):
    text = path.read_text(encoding="utf-8")
    checked += 1
    if "\\n            " in text and re.search(r";\\\\n", text):
        errors.append(f"{path}: literal escaped newline appears between C# statements")
    if "TODO_COMPILE_ERROR" in text:
        errors.append(f"{path}: compile-error sentinel remains")
    # Strip comments and string/char literals before checking delimiter balance.
    cleaned = re.sub(r'//[^\n]*|/\*.*?\*/|"(?:\\\\.|[^"\\\\])*"|\'(?:\\\\.|[^\'\\\\])*\'', "", text, flags=re.S)
    for opening, closing in (("{", "}"), ("(", ")"), ("[", "]")):
        depth = 0
        for char in cleaned:
            if char == opening:
                depth += 1
            elif char == closing:
                depth -= 1
                if depth < 0:
                    errors.append(f"{path}: unmatched {closing}")
                    break
        if depth > 0:
            errors.append(f"{path}: unclosed {opening}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"PASS: checked {checked} C# source files for delimiter balance and known malformed-line patterns.")
print("NOTE: this is not Unity compilation or Play Mode validation.")
