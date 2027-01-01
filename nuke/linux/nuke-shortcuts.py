#!/usr/bin/env python3
"""Install per-user Nuke launchers from Ubuntu Files or a terminal."""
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
MENU = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "applications"
MODES = [
    ("Nuke", "", ("nuke",)),
    ("NukeX", "--nukex", ("nukex",)),
    ("Nuke Studio", "--studio", ("nukestudio", "nukes", "studio", "ns")),
]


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
                    score = (-rank, "app" in stem, path.parent == ROOT / "plugins/icons",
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
    icons, candidates = find_icons()
    MENU.mkdir(parents=True, exist_ok=True)
    backup = None
    validator = shutil.which("desktop-file-validate")
    with tempfile.TemporaryDirectory(dir=MENU, prefix=".nuke-") as tmp:
        staged = []
        for name, flag, _ in MODES:
            ident = name.replace(" ", "") + VERSION
            icon = icons.get(name) or icons.get("Nuke") or "applications-graphics"
            # Qt's X11 backend uses RESOURCE_NAME for the WM_CLASS instance.
            # GNOME can match that instance to the launcher's StartupWMClass.
            command = f'/usr/bin/env QT_QPA_PLATFORM=xcb RESOURCE_NAME={ident} "{BINARY}"'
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
StartupWMClass={ident}
"""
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
                    parent = Path.home() / ".local/share/nuke-shortcut-backups"
                    parent.mkdir(parents=True, exist_ok=True)
                    backup = Path(tempfile.mkdtemp(dir=parent, prefix=VERSION + "-"))
                shutil.copy2(target, backup / target.name)
            staged.append((new, target))
        for new, target in staged:
            new.replace(target)

    summary = [f"Launchers ready in {MENU}"]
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
    summary.append("Quit any open Nuke windows and launch a new one from Applications.")
    report("\n".join(summary))


if __name__ == "__main__":
    try:
        install()
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        report(f"Could not finish installing shortcuts. {error}", error=True)
        sys.exit(1)
