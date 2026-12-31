#!/usr/bin/env python3
"""Lightweight Unity C# source sanity checks; this is not a C# compiler."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
UNITY = ROOT / "UnityProject" / "Assets"
errors = []
checked = 0


def strip_comments_and_literals(source):
    """Replace comments and C# string/char literals with spaces, preserving newlines."""
    out = []
    i = 0
    state = "code"
    while i < len(source):
        ch = source[i]
        nxt = source[i + 1] if i + 1 < len(source) else ""
        if state == "code":
            if ch == "/" and nxt == "/":
                out.extend("  ")
                i += 2
                state = "line"
                continue
            if ch == "/" and nxt == "*":
                out.extend("  ")
                i += 2
                state = "block"
                continue
            if ch == '"':
                out.append(" ")
                i += 1
                state = "string"
                continue
            if ch == "'":
                out.append(" ")
                i += 1
                state = "char"
                continue
            out.append(ch)
            i += 1
            continue
        if state == "line":
            if ch == "\n":
                out.append("\n")
                state = "code"
            else:
                out.append(" ")
            i += 1
            continue
        if state == "block":
            if ch == "*" and nxt == "/":
                out.extend("  ")
                i += 2
                state = "code"
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
            continue
        if state in ("string", "char"):
            quote = '"' if state == "string" else "'"
            if ch == "\\":
                out.append(" ")
                if i + 1 < len(source):
                    out.append("\n" if source[i + 1] == "\n" else " ")
                i += 2
            elif ch == quote:
                out.append(" ")
                i += 1
                state = "code"
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
    return "".join(out)


for path in UNITY.rglob("*.cs"):
    source = path.read_text(encoding="utf-8")
    checked += 1
    if ";\\n" in source or "}\\n" in source:
        errors.append(f"{path}: literal escaped newline found between C# statements")
    if "TODO_COMPILE_ERROR" in source:
        errors.append(f"{path}: compile-error sentinel remains")

    code = strip_comments_and_literals(source)
    for opening, closing in (("{", "}"), ("(", ")"), ("[", "]")):
        depth = 0
        for char in code:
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
print(f"PASS: checked {checked} C# files for delimiter balance and malformed escaped newlines.")
print("NOTE: this is a source sanity check, not Unity compilation or Play Mode validation.")
