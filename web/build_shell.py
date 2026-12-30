#!/usr/bin/env python3
"""Builds web/shell.html, the custom HTML shell for the Web export.

The loading screen draws the game's own art, so this inlines each PNG named
as %%path%% in web/shell.src.html as a data URI. Run it again after editing
any of that art, then re-export:

    python3 web/build_shell.py
"""
import base64
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "web" / "shell.src.html"
OUT = ROOT / "web" / "shell.html"


def inline(match: re.Match) -> str:
    data = (ROOT / match.group(1)).read_bytes()
    return "data:image/png;base64," + base64.b64encode(data).decode("ascii")


html = re.sub(r"%%([\w/.-]+\.png)%%", inline, SRC.read_text())
OUT.write_text(html)
print(f"wrote {OUT.relative_to(ROOT)} ({len(html) // 1024} KiB)")
