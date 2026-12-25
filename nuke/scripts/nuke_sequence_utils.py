"""Shared disk matching for Read tools. No Nuke session required."""
import os
import re

TOKEN = re.compile(r"#+|%0?(\d*)d")
VERSION = re.compile(r"(?<![A-Za-z0-9])[vV](\d+)(?![A-Za-z0-9])")


def sequence_pattern(name):
    token = TOKEN.search(name)
    if not token:
        return None
    width = len(token[0]) if token[0].startswith("#") else int(token[1] or 0)
    digits = rf"([0-9]{{{width}}})" if width else r"([0-9]+)"
    return re.compile(re.escape(name[:token.start()]) + digits + re.escape(name[token.end():]))


def get_sequence_range(path):
    folder, name = os.path.split(path)
    pattern = sequence_pattern(name)
    if not pattern:
        return None, None
    frames = []
    with os.scandir(folder or ".") as entries:
        for entry in entries:
            match = pattern.fullmatch(entry.name)
            if match and entry.is_file():
                frames.append(int(match[1]))
    return (min(frames), max(frames)) if frames else (None, None)


def resolve_existing_path(path, extensions):
    folder, name = os.path.split(path)
    stem, ext = os.path.splitext(name)
    pattern = sequence_pattern(stem) or re.compile(re.escape(stem))
    alternatives = set()
    try:
        with os.scandir(folder or ".") as entries:
            for entry in entries:
                base, suffix = os.path.splitext(entry.name)
                if not pattern.fullmatch(base) or not entry.is_file():
                    continue
                if suffix == ext:
                    return path
                if suffix.lower() in extensions:
                    alternatives.add(suffix)
    except FileNotFoundError:
        return None
    if len(alternatives) == 1:
        return os.path.join(folder, stem + alternatives.pop()).replace("\\", "/")
    return None


def find_latest(path, extensions):
    parts = path.replace("\\", "/").split("/")
    for index, part in enumerate(parts):
        match = VERSION.search(part)
        if match:
            break
    else:
        return None, "No version token found."

    parent = os.path.dirname("/".join(parts[:index + 1])) or "."
    old = match[0]
    prefix, suffix = part[:match.start()], part[match.end():]
    sibling = re.compile(re.escape(prefix) + r"([vV][0-9]+)" + re.escape(suffix))
    file_version = index == len(parts) - 1
    if file_version:
        tail_pattern = sequence_pattern(suffix.rsplit(".", 1)[0])
        tail_regex = tail_pattern.pattern if tail_pattern else re.escape(suffix.rsplit(".", 1)[0])
        sibling = re.compile(re.escape(prefix) + r"([vV][0-9]+)" + tail_regex + r"\.[^.]+")
    candidates = set()
    with os.scandir(parent) as entries:
        for entry in entries:
            hit = sibling.fullmatch(entry.name)
            if hit and entry.is_dir() == (index < len(parts) - 1):
                number = int(hit[1][1:])
                if number > int(old[1:]):
                    name = prefix + hit[1] + suffix if file_version else entry.name
                    candidates.add((number, hit[1], name))

    for _, tag, name in sorted(candidates, reverse=True):
        def replace_version(token):
            return tag if token[0].lower() == old.lower() else token[0]

        tail = [VERSION.sub(replace_version, item) for item in parts[index + 1:]]
        candidate = "/".join(parts[:index] + [name] + tail)
        resolved = resolve_existing_path(candidate, extensions)
        if resolved:
            return (old, tag, resolved), "New version found."
    return None, "No newer matching source found."
