"""Check tracked wiki Markdown from the repository root. See check_links.yml for dependencies."""
import os
import posixpath as path
import subprocess
from collections import defaultdict
from pathlib import Path, PurePosixPath
from urllib.parse import unquote, urlsplit

from github_slugger import GithubSlugger
from markdown_it import MarkdownIt


def inline_text(tokens):
    return "".join(t.content for t in tokens if t.type in ("text", "code_inline", "image"))


def links(block):
    # Markdown-it maps source lines to blocks. Count breaks inside multiline lists.
    line = block.map[0] + 1
    for i, token in enumerate(block.children):
        if token.type in ("hardbreak", "softbreak"):
            line += 1
        elif token.type == "image":
            yield line, token.attrGet("src"), None
        elif token.type == "link_open":
            end = next(j for j in range(i + 1, len(block.children))
                       if block.children[j].type == "link_close")
            yield line, token.attrGet("href"), inline_text(block.children[i + 1:end])


def main():
    # Git paths preserve exact case even on a case-insensitive filesystem.
    tracked = subprocess.check_output(["git", "ls-files", "-z"]).decode().split("\0")
    files = {f for f in tracked if f and Path(f).is_file()}
    folders = {str(d) for f in files for d in PurePosixPath(f).parents}
    pages = {f for f in files if f.lower().endswith(".md")}
    parser = MarkdownIt().enable("table").enable("strikethrough")
    anchors = defaultdict(set)
    titles = {}
    edges = defaultdict(set)
    errors = []
    refs = []
    for page in sorted(pages):
        slugger = GithubSlugger()
        tokens = parser.parse(Path(page).read_text(encoding="utf-8"))
        for i, block in enumerate(tokens):
            if block.type != "inline":
                continue
            if tokens[i - 1].type == "heading_open":
                text = inline_text(block.children)
                anchors[page].add(slugger.slug(text))
                if tokens[i - 1].tag == "h1":
                    titles.setdefault(page, text)
            for line, url, label in links(block):
                refs.append((page, line, url, label))

    count = 0
    for page, line, url, label in refs:
        ref = urlsplit(url)
        if ref.scheme or ref.netloc:
            continue
        count += 1
        name = unquote(ref.path)
        target = page
        if name:
            base = "" if name.startswith("/") else path.dirname(page)
            target = path.normpath(path.join(base, name.lstrip("/")))
        fragment = unquote(ref.fragment)
        if target not in files and target not in folders:
            errors.append((page, line, f"Missing target or incorrect case: {url}"))
            continue
        if target in folders:
            target = path.normpath(path.join(target, "README.md"))
        if fragment and target in pages and fragment not in anchors[target]:
            errors.append((page, line, f"Heading not found: {url}"))
        if label is None or target not in pages:
            continue
        edges[page].add(target)
        if name and not fragment and (page == "README.md" or path.basename(page) == "index.md"):
            if titles.get(target) != label:
                errors.append((page, line, f"{target}: label {label!r} differs from title {titles.get(target)!r}"))

    seen = set()
    todo = ["README.md"]
    while todo:
        page = todo.pop()
        if page not in seen:
            seen.add(page)
            todo.extend(edges[page] - seen)
    if "README.md" not in pages:
        errors.append(("README.md", 1, "Missing root README"))
    for page in sorted(pages - seen):
        errors.append((page, 1, "Unreachable from README.md"))

    for page, line, message in errors:
        if os.getenv("GITHUB_ACTIONS"):
            def escape(value):
                return value.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")
            filename = escape(page).replace(",", "%2C").replace(":", "%3A")
            print(f"::error file={filename},line={line}::{escape(message)}")
        else:
            print(f"{page}:{line}: {message}")
    print(f"{len(pages)} pages, {count} internal links, {len(errors)} issues")
    return int(bool(errors))


if __name__ == "__main__":
    raise SystemExit(main())
