#!/usr/bin/env python3
"""把仓库里的 Markdown 文档转成同目录的同名 .html，方便直接在浏览器里阅读。

用法（在仓库根目录执行）：
    python tools/build_html.py                                   # 转换全部文档
    python tools/build_html.py lessons/03_timer_and_tween/README.md   # 只转一个

Markdown 仍然是唯一的源文件，改完 .md 必须重新跑一次本脚本。
依赖：pip install markdown pygments
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

import markdown
from pygments.formatters import HtmlFormatter

ROOT = Path(__file__).resolve().parent.parent

CSS = """
:root {
  --bg: #ffffff; --fg: #24292f; --muted: #57606a; --border: #d0d7de;
  --code-bg: #f6f8fa; --link: #0969da; --accent: #478cbf; --zebra: #f6f8fa;
  --quote-bg: #f0f6fc; --summary-bg: #eef3f8;
}
@media (prefers-color-scheme: dark) {
  :root {
    --bg: #1e1f22; --fg: #d6d9de; --muted: #9aa0a6; --border: #3a3d42;
    --code-bg: #27292d; --link: #6cb6ff; --accent: #6fb3e0; --zebra: #25272b;
    --quote-bg: #26303a; --summary-bg: #2b3138;
  }
}
* { box-sizing: border-box; }
html { background: var(--bg); }
body {
  margin: 0; color: var(--fg); background: var(--bg);
  font-family: "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "Segoe UI", system-ui, sans-serif;
  font-size: 16px; line-height: 1.75;
}
.page { max-width: 920px; margin: 0 auto; padding: 24px 20px 80px; }
nav.top { display: flex; gap: 16px; flex-wrap: wrap; font-size: 14px; color: var(--muted);
  border-bottom: 1px solid var(--border); padding-bottom: 10px; margin-bottom: 24px; }
nav.top a { color: var(--muted); }
nav.top a:hover { color: var(--link); }
nav.bottom { display: flex; justify-content: space-between; gap: 16px; margin-top: 48px;
  padding-top: 16px; border-top: 1px solid var(--border); font-size: 15px; }
a { color: var(--link); text-decoration: none; }
a:hover { text-decoration: underline; }
h1 { font-size: 2em; line-height: 1.3; border-bottom: 2px solid var(--accent); padding-bottom: 8px; margin: 0 0 16px; }
h2 { font-size: 1.5em; margin: 2.2em 0 0.8em; padding-bottom: 6px; border-bottom: 1px solid var(--border); }
h3 { font-size: 1.2em; margin: 1.8em 0 0.6em; }
p { margin: 0 0 1em; }
ul, ol { padding-left: 1.6em; }
li { margin: 0.25em 0; }
li > p { margin: 0.3em 0; }
blockquote { margin: 0 0 1em; padding: 10px 16px; background: var(--quote-bg);
  border-left: 4px solid var(--accent); color: var(--muted); border-radius: 0 6px 6px 0; }
blockquote p { margin: 0; }
code, pre { font-family: Consolas, "Cascadia Code", "JetBrains Mono", "Noto Sans Mono CJK SC", monospace; }
code { background: var(--code-bg); padding: 2px 6px; border-radius: 4px; font-size: 0.9em; }
pre { background: var(--code-bg); border: 1px solid var(--border); border-radius: 8px;
  padding: 14px 16px; overflow-x: auto; line-height: 1.55; margin: 0 0 1.2em; tab-size: 4; }
pre code { background: none; padding: 0; font-size: 0.92em; }
.hl { margin: 0 0 1.2em; }
.hl pre { margin: 0; }
/* Pygments 的 GDScript 词法不认识 @export 这类注解，会把 @ 标成错误并画红框，这里取消 */
.hl .err { border: none !important; background: none !important; color: inherit !important; }
table { border-collapse: collapse; width: 100%; margin: 0 0 1.4em; font-size: 0.95em; display: block; overflow-x: auto; }
th, td { border: 1px solid var(--border); padding: 8px 12px; text-align: left; vertical-align: top; }
th { background: var(--summary-bg); }
tbody tr:nth-child(even) { background: var(--zebra); }
img { max-width: 100%; height: auto; border-radius: 8px; border: 1px solid var(--border); display: block; margin: 0 0 1.4em; }
details { border: 1px solid var(--border); border-radius: 8px; padding: 0 16px; margin: 0 0 1.4em; }
details > summary { cursor: pointer; font-weight: 600; padding: 10px 0; }
details[open] > summary { border-bottom: 1px solid var(--border); margin-bottom: 12px; }
details.toc { padding: 0 16px; }
details.toc ul { margin: 0 0 12px; }
hr { border: 0; border-top: 1px solid var(--border); margin: 2em 0; }
strong { font-weight: 650; }
kbd { border: 1px solid var(--border); border-radius: 4px; padding: 1px 6px; font-size: 0.9em; background: var(--code-bg); }
@media (max-width: 640px) { body { font-size: 15px; } .page { padding: 16px 14px 60px; } h1 { font-size: 1.6em; } }
"""

TEMPLATE = """<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<style>
{css}
{pygments_light}
@media (prefers-color-scheme: dark) {{
{pygments_dark}
}}
</style>
</head>
<body>
<div class="page">
<nav class="top">{top_nav}</nav>
{body}
<nav class="bottom">{bottom_nav}</nav>
</div>
</body>
</html>
"""


def find_sources() -> list[Path]:
    files = [ROOT / "README.md"]
    files += sorted((ROOT / "docs").glob("*.md"))
    files += sorted((ROOT / "lessons").glob("*/README.md"))
    files += sorted((ROOT / "capstone").glob("README.md"))
    return [f for f in files if f.exists()]


def rel_link(from_file: Path, to_file: Path) -> str:
    return os.path.relpath(to_file, from_file.parent).replace(os.sep, "/")


def extract_title(text: str, fallback: str) -> str:
    for line in text.splitlines():
        if line.startswith("# "):
            return line[2:].strip()
    return fallback


def lesson_neighbors(src: Path, lessons: list[Path]) -> tuple[Path | None, Path | None]:
    if src not in lessons:
        return None, None
    i = lessons.index(src)
    prev_l = lessons[i - 1] if i > 0 else None
    next_l = lessons[i + 1] if i + 1 < len(lessons) else None
    return prev_l, next_l


def convert(src: Path, lessons: list[Path]) -> Path:
    text = src.read_text(encoding="utf-8")
    # <details> 里的内容也是 Markdown，加 markdown="1" 让 md_in_html 扩展处理它
    text = text.replace("<details>", '<details markdown="1">')

    md = markdown.Markdown(
        extensions=["extra", "codehilite", "toc", "sane_lists"],
        extension_configs={
            "codehilite": {"css_class": "hl", "guess_lang": False},
            "toc": {"permalink": False, "toc_depth": "2-3"},
        },
    )
    body = md.convert(text)
    # 仓库内部的 .md 链接改成 .html，外部链接不动
    body = re.sub(r'href="(?!https?://)([^"#]+)\.md(#[^"]*)?"', r'href="\1.html\2"', body)

    title = extract_title(text, src.stem)
    index_html = ROOT / "README.html"
    concepts_html = ROOT / "docs" / "concepts.html"

    top = []
    if src != ROOT / "README.md":
        top.append(f'<a href="{rel_link(src, index_html)}">课程总览</a>')
    if src != ROOT / "docs" / "concepts.md" and concepts_html.with_suffix(".md").exists():
        top.append(f'<a href="{rel_link(src, concepts_html)}">概念速查</a>')
    top.append('<span>本页由 tools/build_html.py 从同目录的 README.md 生成</span>')

    prev_l, next_l = lesson_neighbors(src, lessons)
    bottom = []
    if prev_l:
        bottom.append(f'<a href="{rel_link(src, prev_l.with_suffix(".html"))}">← 上一课：{extract_title(prev_l.read_text(encoding="utf-8"), prev_l.parent.name)}</a>')
    else:
        bottom.append("<span></span>")
    if next_l:
        bottom.append(f'<a href="{rel_link(src, next_l.with_suffix(".html"))}">下一课：{extract_title(next_l.read_text(encoding="utf-8"), next_l.parent.name)} →</a>')
    else:
        bottom.append("<span></span>")

    # 目录放在一级标题之后、正文之前，默认折叠
    if src in lessons and getattr(md, "toc", "").strip() and "</h1>" in body:
        toc_html = f'<details class="toc"><summary>目录</summary>{md.toc}</details>'
        head, rest = body.split("</h1>", 1)
        body = f"{head}</h1>\n{toc_html}\n{rest}"

    html = TEMPLATE.format(
        title=title,
        css=CSS,
        pygments_light=HtmlFormatter(style="friendly").get_style_defs(".hl"),
        pygments_dark=HtmlFormatter(style="monokai").get_style_defs(".hl"),
        top_nav=" · ".join(top),
        body=body,
        bottom_nav="".join(bottom),
    )
    out = src.with_suffix(".html")
    out.write_text(html, encoding="utf-8")
    return out


def main(argv: list[str]) -> int:
    lessons = sorted((ROOT / "lessons").glob("*/README.md"))
    targets = [Path(a).resolve() for a in argv] if argv else find_sources()
    for src in targets:
        if not src.exists():
            print(f"跳过，文件不存在：{src}")
            continue
        out = convert(src, lessons)
        print(f"{src.relative_to(ROOT)} -> {out.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
