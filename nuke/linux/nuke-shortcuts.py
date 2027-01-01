#!/usr/bin/env python3
"""Install per-user Nuke launchers, script associations and a Files icon."""
from pathlib import Path
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile

BUILD = re.compile(r"Nuke *([0-9]+)\.([0-9]+)v([0-9]+)")
LOCATIONS = (Path.home() / "Applications", Path("/usr/local"), Path("/opt"),
             Path.home() / ".local/opt", Path.home())
DATA = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
MENU = DATA / "applications"
MIME = DATA / "mime"
THEME = DATA / "icons/hicolor"
ICON_NAME = "foundry-nuke-script"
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


def check_build(root):
    """Inspect the folder and executable names without launching Nuke."""
    match = BUILD.fullmatch(root.name)
    if not match or not root.is_dir():
        return None
    major, minor, _ = match.groups()
    for prefix in ("Nuke", "Nuke "):
        binary = root / f"{prefix}{major}.{minor}"
        if binary.is_file() and os.access(binary, os.X_OK):
            return tuple(map(int, match.groups())), binary
    return None


def locate(folder):
    if folder:
        folder = folder.expanduser().absolute()
        roots = [folder]
    else:
        roots = []
        for base in LOCATIONS:
            for parent in (base, base / "Foundry", base / "TheFoundry", base / "Nuke"):
                roots.extend(sorted(parent.glob("Nuke*")))
    candidates = [build for build in map(check_build, roots) if build]
    if not candidates:
        where = str(folder) if folder else ", ".join(map(str, LOCATIONS))
        raise ValueError(f"No runnable Nuke build found in {where}.\n"
                         "Pass the installation folder (e.g. Nuke17.1v3) as an argument. "
                         "No changes made.")
    # Stable sort keeps the home Applications folder first for identical versions.
    return sorted(candidates, key=lambda item: item[0], reverse=True)


def desktop_filename(name):
    """Keep the previous installer's desktop ID so existing GNOME pins survive."""
    stem = name.replace(" ", "")
    current = stem + "-current.desktop"
    target = MENU / current
    if target.is_file() and not target.is_symlink():
        if "X-NukeShortcuts-Managed=true" not in target.read_text(encoding="utf-8").splitlines():
            raise ValueError(f"Unrecognised shortcut at {target}. No launchers changed.")
        return current
    owned = []
    for path in MENU.glob(stem + "[0-9]*.desktop"):
        if path.is_symlink() or not path.is_file():
            continue
        suffix = path.stem[len(stem):]
        match = BUILD.fullmatch("Nuke" + suffix)
        if not match:
            continue
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except (OSError, UnicodeError):
            continue
        instance = ("Nuke" if name in ("Nuke NC", "Nuke Indie") else stem) + suffix
        prefix = f'Exec=/usr/bin/env QT_QPA_PLATFORM=xcb RESOURCE_NAME={instance} "'
        if ("X-NukeShortcuts-Managed=true" in lines or
                (f"Name={name} {suffix}" in lines and any(line.startswith(prefix) for line in lines))):
            owned.append((tuple(map(int, match.groups())), path.name))
    return max(owned)[1] if owned else current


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


def associate_scripts(has_icon, filenames):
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
        subprocess.run(["gio", "mime", mime, filenames[name]], check=True)


def find_icons(root):
    found = {name: [] for name, _, _ in MODES}
    possible = []
    for folder, _, files in os.walk(root):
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
                possible.append(str(path.relative_to(root)))
            stem = re.sub(r"^(?:the)?foundry", "", stem)
            for name, _, aliases in MODES:
                for rank, alias in enumerate(aliases):
                    if not stem.startswith(alias):
                        continue
                    m = re.fullmatch(r"(?:app(?:lication)?)?(?:icon)?(\d{1,4})?(?:x\d+)?(?:@2x)?", stem[len(alias):])
                    if not m:
                        continue
                    size = int(m.group(1) or 0)
                    score = (-rank, path.suffix.lower() != ".ico", "app" in stem, path.parent == root / "plugins/icons",
                              path.suffix.lower() == ".svg", size, path.suffix.lower() == ".png")
                    found[name].append((score, path))
    return {name: max(items)[1] for name, items in found.items() if items}, sorted(possible)


def report(message, error=False):
    print(message, file=sys.stderr if error else sys.stdout)
    if (not sys.stdout.isatty() and (os.getenv("DISPLAY") or os.getenv("WAYLAND_DISPLAY"))
            and shutil.which("zenity")):
        subprocess.run(["zenity", "--error" if error else "--info", "--no-markup",
                        "--title=Nuke shortcuts", "--width=480", "--text=" + message])


def install(args):
    if os.geteuid() == 0:
        raise ValueError("Run this without sudo, from your own Ubuntu account.")
    candidates = locate(args.folder)
    if args.list:
        for _, binary in candidates:
            print(binary.parent)
        return
    (major, minor, build), binary = candidates[0]
    version = f"{major}.{minor}v{build}"
    root = binary.parent
    if any(c in str(binary) for c in '\n\r"\\$%`'):
        raise ValueError("Unsupported character in installation path. No changes made.")
    if args.icon and not args.icon.expanduser().is_file():
        raise ValueError(f"Missing file icon at {args.icon}. No changes made.")
    for tool in ("gio", "update-mime-database"):
        if not shutil.which(tool):
            raise ValueError(f"Missing command {tool}. No changes made.")
    icons, possible = find_icons(root)
    MENU.mkdir(parents=True, exist_ok=True)
    backup = None
    validator = shutil.which("desktop-file-validate")
    with tempfile.TemporaryDirectory(dir=MENU, prefix=".nuke-") as tmp:
        staged = []
        launchers = [(name, flag) for name, flag, _ in MODES]
        launchers.extend((name, flag) for _, _, name, flag in SCRIPTS[1:])
        mime_types = {name: mime for _, mime, name, _ in SCRIPTS}
        filenames = {name: desktop_filename(name) for name, _ in launchers}
        for name, flag in launchers:
            ident = name.replace(" ", "") + version
            hidden = name in mime_types and name != "Nuke"
            instance = "Nuke" + version if hidden else ident
            icon = icons.get(name) or icons.get("Nuke") or "applications-graphics"
            # Qt's X11 backend uses RESOURCE_NAME for the WM_CLASS instance.
            # GNOME can match that instance to the launcher's StartupWMClass.
            command = f'/usr/bin/env QT_QPA_PLATFORM=xcb RESOURCE_NAME={instance} "{binary}"'
            if flag:
                command += " " + flag
            entry = f"""[Desktop Entry]
Type=Application
Name={name} {version}
X-NukeShortcuts-Managed=true
Exec={command} %f
Icon={icon}
Terminal=false
Categories=Graphics;2DGraphics;
StartupNotify=true
"""
            entry += "NoDisplay=true\n" if hidden else f"StartupWMClass={ident}\n"
            if name in mime_types:
                entry += f"MimeType={mime_types[name]};\n"
            target = MENU / filenames[name]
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
                    backup = Path(tempfile.mkdtemp(dir=parent, prefix=version + "-"))
                shutil.copy2(target, backup / target.name)
            staged.append((new, target))
        for new, target in staged:
            new.replace(target)

    has_icon = install_file_icon(args.icon.expanduser() if args.icon else icons.get("Nuke"))
    associate_scripts(has_icon, filenames)
    summary = [f"Selected Nuke {version} in {root}", f"Launchers ready in {MENU}",
               "Script defaults set for .nk, .nknc and .nkind."]
    if not has_icon:
        summary.append("No Nuke file icon found. Run again with --icon /path/to/icon.png.")
    if backup:
        summary.append(f"Previous launchers saved in {backup}")
    for name, _, _ in MODES:
        if name in icons:
            summary.append(f"{name}  →  {icons[name].relative_to(root)}")
        else:
            summary.append(f"{name}  →  Using a fallback icon. No matching product icon found.")
    if len(icons) < len(MODES):
        print("Other possible icon files:")
        print("\n".join(possible[:30]) or "(none)")
    summary.append("Reopen Files and double-click a Nuke script to test it.")
    report("\n".join(summary))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", nargs="?", type=Path, help="use a specific Nuke build folder")
    parser.add_argument("--list", action="store_true", help="list builds without changing anything")
    parser.add_argument("--icon", type=Path, help="use a PNG or SVG as the script file icon")
    try:
        install(parser.parse_args())
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        report(f"Could not finish installing shortcuts. {error}", error=True)
        sys.exit(1)
