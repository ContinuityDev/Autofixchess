#!/usr/bin/env python3
"""Render CHANGES.md into a simple static HTML page for GitHub Pages."""

from __future__ import annotations

import argparse
import html
from pathlib import Path


def render(md_text: str) -> str:
    lines = md_text.splitlines()
    body: list[str] = []
    in_list = False

    def close_list() -> None:
        nonlocal in_list
        if in_list:
            body.append("</ul>")
            in_list = False

    for raw in lines:
        line = raw.rstrip()
        if not line.strip():
            close_list()
            continue
        if line.startswith("# "):
            close_list()
            body.append(f"<h1>{html.escape(line[2:].strip())}</h1>")
            continue
        if line.startswith("## "):
            close_list()
            body.append(f"<h2>{html.escape(line[3:].strip())}</h2>")
            continue

        item = None
        if line.startswith("- [ ] "):
            item = ("☐", line[6:])
        elif line.startswith("- [x] ") or line.startswith("- [X] "):
            item = ("☑", line[6:])
        elif line.startswith("- "):
            item = (None, line[2:])

        if item is not None:
            if not in_list:
                body.append("<ul>")
                in_list = True
            mark, text = item
            prefix = f"{mark} " if mark else ""
            body.append(f"<li>{prefix}{html.escape(text)}</li>")
            continue

        close_list()
        body.append(f"<p>{html.escape(line)}</p>")

    close_list()
    joined = "\n".join(body)
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Autofixchess — Changes</title>
  <style>
    body {{ margin: 2rem auto; max-width: 42rem; padding: 0 1rem 3rem;
           font-family: Georgia, "Times New Roman", serif; line-height: 1.5;
           color: #1a1a1a; background: #f7f4ef; }}
    a {{ color: #0b3d2e; }}
    h1, h2 {{ font-family: "Segoe UI", sans-serif; }}
    ul {{ padding-left: 1.2rem; }}
    li {{ margin: 0.35rem 0; }}
  </style>
</head>
<body>
  <p><a href="./">← Back to game</a></p>
  {joined}
</body>
</html>
"""


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("markdown")
    parser.add_argument("output")
    args = parser.parse_args()

    md_path = Path(args.markdown)
    out_path = Path(args.output)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(render(md_path.read_text(encoding="utf-8")), encoding="utf-8")
    print(f"wrote {out_path}")


if __name__ == "__main__":
    main()
