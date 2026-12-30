#!/usr/bin/env python3
"""Convert docs/medium-draft.md into an HTML fragment that Medium's editor accepts on paste.

The output (docs/medium/body.html) is fetched by the Medium tab and dispatched as a
synthetic ClipboardEvent('paste') in Tools/medium_publish.md's workflow. Images point at
GitHub Raw so Medium can download and re-host them on cdn-images-1.medium.com.

Usage: python3 Tools/make_medium_body.py
"""
from __future__ import annotations

import html
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DRAFT = ROOT / "docs/medium-draft.md"
OUT = ROOT / "docs/medium/body.html"
RAW_BASE = "https://raw.githubusercontent.com/wcrae122/IslandPeaks/main/docs/medium/"


def inline(text: str) -> str:
    tokens: list[str] = []

    def stash(value: str) -> str:
        tokens.append(value)
        return f"\x00{len(tokens) - 1}\x00"

    # 1. inline code (escaped, protected from bold/italic parsing)
    def code_repl(match: re.Match[str]) -> str:
        return stash("<code>" + html.escape(match.group(1), quote=False) + "</code>")

    text = re.sub(r"`([^`]+)`", code_repl, text)

    # 2. autolinks written as <https://...>
    def auto_repl(match: re.Match[str]) -> str:
        url = html.escape(match.group(1), quote=True)
        return stash(f'<a href="{url}">{html.escape(match.group(1), quote=False)}</a>')

    text = re.sub(r"<(https?://[^>\s]+)>", auto_repl, text)

    # 3. escape the rest, then links, bold, italic
    text = html.escape(text, quote=False)

    def link_repl(match: re.Match[str]) -> str:
        label, url = match.group(1), html.escape(match.group(2), quote=True)
        return f'<a href="{url}">{label}</a>'

    text = re.sub(r"\[([^\]]+)\]\((https?://[^)\s]+)\)", link_repl, text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    text = re.sub(r"(?<!\*)\*(?!\*)(.+?)(?<!\*)\*(?!\*)", r"<em>\1</em>", text)

    # 4. restore protected tokens (reverse order so nested placeholders resolve)
    for index in range(len(tokens) - 1, -1, -1):
        text = text.replace(f"\x00{index}\x00", tokens[index])
    return text


def convert(md: str) -> tuple[str, list[dict[str, str]], int]:
    lines = md.splitlines()
    out: list[str] = []
    figures: list[dict[str, str]] = []
    i = 0
    lists = 0
    title_skipped = False

    while i < len(lines):
        raw = lines[i]
        line = raw.strip()
        i += 1

        if not line:
            continue
        if line == "---":
            continue
        if line.startswith("# ") and not title_skipped:
            title_skipped = True
            continue
        if line.startswith("標籤："):
            continue

        # image
        m = re.fullmatch(r"!\[(.*?)\]\((.*?)\)", line)
        if m:
            alt, path = m.group(1), m.group(2)
            filename = Path(path).name
            if not (ROOT / "docs/medium" / filename).exists():
                raise SystemExit(f"missing medium figure: {filename}")
            # 圖片不用整篇貼上處理：先放一個標記段落，之後逐一選取標記、貼上單張 figure，
            # Medium 才會立刻透過它的圖片 proxy 下載並重新托管到 cdn-images-1.medium.com。
            out.append(f"<p>[[IMG:{filename}]]</p>")
            figures.append({"file": filename, "src": f"{RAW_BASE}{filename}", "alt": alt})
            continue

        # headings
        if line.startswith("## "):
            out.append(f"<h2>{inline(line[3:].strip())}</h2>")
            continue
        if line.startswith("### "):
            out.append(f"<h3>{inline(line[4:].strip())}</h3>")
            continue

        # blockquote
        if line.startswith(">"):
            quote = line.lstrip(">").strip()
            out.append(f"<blockquote>{inline(quote)}</blockquote>")
            continue

        # lists
        if re.match(r"^[-*]\s+", line):
            items: list[str] = [re.sub(r"^[-*]\s+", "", line)]
            while i < len(lines) and re.match(r"^[-*]\s+", lines[i].strip()):
                items.append(re.sub(r"^[-*]\s+", "", lines[i].strip()))
                i += 1
            out.append("<ul>" + "".join(f"<li>{inline(item)}</li>" for item in items) + "</ul>")
            lists += 1
            continue

        if re.match(r"^\d+\.\s+", line):
            items = [re.sub(r"^\d+\.\s+", "", line)]
            while i < len(lines) and re.match(r"^\d+\.\s+", lines[i].strip()):
                items.append(re.sub(r"^\d+\.\s+", "", lines[i].strip()))
                i += 1
            out.append("<ol>" + "".join(f"<li>{inline(item)}</li>" for item in items) + "</ol>")
            lists += 1
            continue

        # plain paragraph (one markdown line = one Medium paragraph in this draft)
        out.append(f"<p>{inline(line)}</p>")

    return "\n".join(out) + "\n", figures, lists


def main() -> None:
    md = DRAFT.read_text(encoding="utf-8")
    body, figures, lists = convert(md)
    OUT.write_text(body, encoding="utf-8")
    (OUT.parent / "figures.json").write_text(json.dumps(figures, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {OUT.relative_to(ROOT)}: {len(body)} chars, {len(figures)} image markers, {lists} lists")


if __name__ == "__main__":
    main()
