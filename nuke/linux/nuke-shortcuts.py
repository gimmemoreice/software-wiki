#!/usr/bin/env python3
"""Install per-user Nuke launchers, script associations and a Files icon."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import sys
import tempfile

VERSION = "17.1v3"
ROOT = Path.home() / "Applications" / ("Nuke" + VERSION)
BINARY = ROOT / ("Nuke" + VERSION.split("v")[0])
DATA = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
MENU = DATA / "applications"
MIME = DATA / "mime"
THEME = DATA / "icons/hicolor"
ICON_NAME = "foundry-nuke-script"
# Set to a Path to override automatic file icon selection.
FILE_ICON = None
MODES = [
    ("Nuke", "", ("nuke",)),
    ("NukeX", "--nukex", ("nukex",)),
    ("Nuke Studio", "--studio", ("nukestudio", "nukes", "studio", "ns")),
]
# Extension, MIME type, launcher, edition flag. Only the first appears in search.
SCRIPTS = [
    ("nk", "application/x-nuke", "Nuke", ""),
    ("nknc", "application/x-nuke-noncommercial", "Nuke NC", "--nc"),
    ("nkind", "application/x-nuke-indie", "Nuke Indie", "--indie"),
]


def write_data(path, data):
    """Replace only a setup-owned file, without following a destination symlink."""
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.is_symlink():
        raise ValueError(f"Refusing to replace a symbolic link at {path}")
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        new = Path(tmp) / path.name
        new.write_bytes(data)
        new.chmod(0o644)
        new.replace(path)


def install_file_icon(source):
    if not source:
        return False
    data = source.read_bytes()
    ext = source.suffix.lower()
    if ext == ".svg":
        folder = "scalable"
    elif ext in (".png", ".xpm"):
        size = int.from_bytes(data[16:20], "big") if ext == ".png" else 48
        if size not in (16, 22, 24, 32, 36, 48, 64, 72, 96, 128, 192, 256, 512):
            size = 48
        folder = f"{size}x{size}"
    else:
        return False
    write_data(THEME / folder / "mimetypes" / (ICON_NAME + ext), data)
    os.utime(THEME, None)
    if shutil.which("gtk-update-icon-cache"):
        subprocess.run(["gtk-update-icon-cache", "-qft", THEME], check=False)
    return True


def associate_scripts(has_icon):
    icon = (f'    <icon name="{ICON_NAME}"/>\n    <generic-icon name="{ICON_NAME}"/>'
            if has_icon else '    <generic-icon name="application-x-generic"/>')
    xml = ['<?xml version="1.0" encoding="UTF-8"?>',
           '<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">']
    for ext, mime, name, _ in SCRIPTS:
        xml.extend([f'  <mime-type type="{mime}">', f'    <comment>{name} Script</comment>',
                    icon, f'    <glob pattern="*.{ext}" weight="90"/>', '  </mime-type>'])
    xml.append("</mime-info>")
    write_data(MIME / "packages/local-nuke-scripts.xml", ("\n".join(xml) + "\n").encode())
    subprocess.run(["update-mime-database", MIME], check=True)
    if shutil.which("update-desktop-database"):
        subprocess.run(["update-desktop-database", MENU], check=True)
    for _, mime, name, _ in SCRIPTS:
        desktop = name.replace(" ", "") + VERSION + ".desktop"
        subprocess.run(["gio", "mime", mime, desktop], check=True)


def find_icons():
    found = {name: [] for name, _, _ in MODES}
    possible = []
    for folder, _, files in os.walk(ROOT):
        for filename in files:
            if not filename.lower().endswith((".png", ".svg", ".xpm", ".ico")):
                continue
            path = Path(folder) / filename
            stem = re.sub(r"[-_. ]", "", path.stem.lower())
            if not stem.startswith(("nuke", "studio", "ns", "foundry", "thefoundry")):
                continue
            if not path.is_file() or not os.access(path, os.R_OK):
                continue
            if "studio" in stem or "app" in stem or stem.startswith("nukex"):
                possible.append(str(path.relative_to(ROOT)))
            stem = re.sub(r"^(?:the)?foundry", "", stem)
            for name, _, aliases in MODES:
                for rank, alias in enumerate(aliases):
                    if not stem.startswith(alias):
                        continue
                    m = re.fullmatch(r"(?:app(?:lication)?)?(?:icon)?(\d{1,4})?(?:x\d+)?(?:@2x)?", stem[len(alias):])
                    if not m:
                        continue
                    size = int(m.group(1) or 0)
                    score = (-rank, path.suffix.lower() != ".ico", "app" in stem, path.parent == ROOT / "plugins/icons",
                              path.suffix.lower() == ".svg", size, path.suffix.lower() == ".png")
                    found[name].append((score, path))
    return {name: max(items)[1] for name, items in found.items() if items}, sorted(possible)


def report(message, error=False):
    print(message, file=sys.stderr if error else sys.stdout)
    if (not sys.stdout.isatty() and (os.getenv("DISPLAY") or os.getenv("WAYLAND_DISPLAY"))
            and shutil.which("zenity")):
        subprocess.run(["zenity", "--error" if error else "--info", "--no-markup",
                        "--title=Nuke shortcuts", "--width=480", "--text=" + message])


def install():
    if os.geteuid() == 0:
        raise ValueError("Run this without sudo, from your own Ubuntu account.")
    if not BINARY.is_file() or not os.access(BINARY, os.X_OK):
        raise ValueError(f"Missing or non-executable Nuke program at {BINARY}. No changes made.")
    if any(c in str(BINARY) for c in '\n\r"\\$%`'):
        raise ValueError("Unsupported character in installation path. No changes made.")
    for tool in ("gio", "update-mime-database"):
        if not shutil.which(tool):
            raise ValueError(f"Missing command {tool}. No changes made.")
    icons, candidates = find_icons()
    MENU.mkdir(parents=True, exist_ok=True)
    backup = None
    validator = shutil.which("desktop-file-validate")
    with tempfile.TemporaryDirectory(dir=MENU, prefix=".nuke-") as tmp:
        staged = []
        launchers = [(name, flag) for name, flag, _ in MODES]
        launchers.extend((name, flag) for _, _, name, flag in SCRIPTS[1:])
        mime_types = {name: mime for _, mime, name, _ in SCRIPTS}
        for name, flag in launchers:
            ident = name.replace(" ", "") + VERSION
            hidden = name in mime_types and name != "Nuke"
            instance = "Nuke" + VERSION if hidden else ident
            icon = icons.get(name) or icons.get("Nuke") or "applications-graphics"
            # Qt's X11 backend uses RESOURCE_NAME for the WM_CLASS instance.
            # GNOME can match that instance to the launcher's StartupWMClass.
            command = f'/usr/bin/env QT_QPA_PLATFORM=xcb RESOURCE_NAME={instance} "{BINARY}"'
            if flag:
                command += " " + flag
            entry = f"""[Desktop Entry]
Type=Application
Name={name} {VERSION}
Exec={command} %f
Icon={icon}
Terminal=false
Categories=Graphics;2DGraphics;
StartupNotify=true
"""
            entry += "NoDisplay=true\n" if hidden else f"StartupWMClass={ident}\n"
            if name in mime_types:
                entry += f"MimeType={mime_types[name]};\n"
            target = MENU / (ident + ".desktop")
            if target.is_symlink() or (target.exists() and not target.is_file()):
                raise ValueError(f"Cannot safely replace {target}. No launchers changed.")
            new = Path(tmp) / target.name
            new.write_text(entry, encoding="utf-8")
            new.chmod(0o644)
            if validator:
                subprocess.run([validator, str(new)], check=True)
            if target.exists():
                if target.read_bytes() == new.read_bytes():
                    continue
                if backup is None:
                    parent = DATA / "nuke-shortcut-backups"
                    parent.mkdir(parents=True, exist_ok=True)
                    backup = Path(tempfile.mkdtemp(dir=parent, prefix=VERSION + "-"))
                shutil.copy2(target, backup / target.name)
            staged.append((new, target))
        for new, target in staged:
            new.replace(target)

    has_icon = install_file_icon(FILE_ICON or icons.get("Nuke"))
    associate_scripts(has_icon)
    summary = [f"Launchers ready in {MENU}", "Script defaults set for .nk, .nknc and .nkind."]
    if not has_icon:
        summary.append("No Nuke file icon found. Set FILE_ICON to a PNG or SVG path and run again.")
    if backup:
        summary.append(f"Previous launchers saved in {backup}")
    for name, _, _ in MODES:
        if name in icons:
            summary.append(f"{name}  →  {icons[name].relative_to(ROOT)}")
        else:
            summary.append(f"{name}  →  Using a fallback icon. No matching product icon found.")
    if len(icons) < len(MODES):
        print("Other possible icon files:")
        print("\n".join(candidates[:30]) or "(none)")
    summary.append("Reopen Files and double-click a Nuke script to test it.")
    report("\n".join(summary))


if __name__ == "__main__":
    try:
        install()
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        report(f"Could not finish installing shortcuts. {error}", error=True)
        sys.exit(1)
