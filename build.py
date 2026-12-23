#!/usr/bin/env python3
"""Writes README.md from the comment at the top of each module.

    python3 build.py          write the README
    python3 build.py --check  fail if it is out of date (used by CI)
"""
import pathlib
import re
import sys
import textwrap

ROOT = pathlib.Path(__file__).resolve().parent
rows, body = [], []
for path in sorted((ROOT / "src").glob("*.luau")):
    name = path.stem
    source = path.read_text(encoding="utf-8")
    text, _, rest = re.search(r"--\[\[\n(.*?)\n\]\]", source, re.S)[1].partition("\n\n")
    text = " ".join(text.removeprefix(f"{name}: ").split())
    text = text[0].upper() + text[1:]
    # Indented lines are code, the others are explanations.
    parts = re.split(r"\n\n(?=\S)", rest)
    code, after = parts[0], " ".join(" ".join(parts[1:]).split())
    first = re.split(r"(?<=[.!?:]) ", text)[0].rstrip(":")
    rows.append(f"| [**{name}**](#{name.lower()}) | {first} |")
    body += [f"### {name}", "", text, "", "```lua", textwrap.dedent(code.replace("\t", "    ")).strip("\n"), "```", ""]
    body += [after, ""] if after else []
    body += [f"[Copy the module](src/{path.name})", ""]
text = (ROOT / "intro.md").read_text(encoding="utf-8").replace("{count}", str(len(rows)))
text += "\n".join(["| Module | What it does |", "| :-- | :-- |", *rows, "", *body]) + (ROOT / "outro.md").read_text(encoding="utf-8")
target = ROOT / "README.md"
if "--check" not in sys.argv:
    target.write_text(text, encoding="utf-8")
elif target.read_text(encoding="utf-8") != text:
    sys.exit("README.md is out of date. Run python3 build.py")
print(f"{len(rows)} modules")
