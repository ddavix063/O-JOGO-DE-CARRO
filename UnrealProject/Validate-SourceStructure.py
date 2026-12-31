from pathlib import Path
import re
import sys

root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "Source" / "UndergroundGame"
if not root.exists():
    raise SystemExit(f"Source directory not found: {root}")

files = sorted([*root.rglob("*.cpp"), *root.rglob("*.h")])
errors = []
pairs = {")": "(", "]": "[", "}": "{"}

for path in files:
    source = path.read_text(encoding="utf-8", errors="replace")
    stack = []
    state = "code"
    line = 1
    i = 0
    while i < len(source):
        char = source[i]
        nxt = source[i + 1] if i + 1 < len(source) else ""
        if char == "\n":
            line += 1
        if state == "code":
            if char == "/" and nxt == "/":
                state = "line"
                i += 2
                continue
            if char == "/" and nxt == "*":
                state = "block"
                i += 2
                continue
            if char == '"':
                state = "string"
                i += 1
                continue
            if char == "'":
                state = "char"
                i += 1
                continue
            if char in "({[":
                stack.append((char, line))
            elif char in ")}]":
                if not stack or stack[-1][0] != pairs[char]:
                    errors.append(f"{path}:{line}: unexpected {char}")
                else:
                    stack.pop()
        elif state == "line":
            if char == "\n":
                state = "code"
        elif state == "block":
            if char == "*" and nxt == "/":
                state = "code"
                i += 2
                continue
        elif state in ("string", "char"):
            if char == "\\":
                i += 2
                continue
            if (state == "string" and char == '"') or (state == "char" and char == "'"):
                state = "code"
        i += 1

    if state in ("block", "string", "char"):
        errors.append(f"{path}:{line}: unterminated {state}")
    if stack:
        errors.append(f"{path}:{stack[-1][1]}: unclosed {stack[-1][0]}")

header_names = {path.name for path in root.rglob("*.h")}
for path in files:
    source = path.read_text(encoding="utf-8", errors="replace")
    for include in re.findall(r'^\s*#include\s+"([^"]+)"', source, re.M):
        if include.startswith("Underground") and not include.endswith(".generated.h") and include not in header_names:
            errors.append(f"{path}: missing local include {include}")

if errors:
    print("\n".join(errors))
    raise SystemExit(1)

print(f"Source structure OK: {len(files)} C++ files, balanced delimiters and local includes resolved.")
