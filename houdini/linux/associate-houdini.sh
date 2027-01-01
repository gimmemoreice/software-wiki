#!/usr/bin/env bash
# Ubuntu / GNOME. Run as your regular user with bash.
# Optional arguments: Houdini installation directory, then a PNG or SVG icon path.
set -euo pipefail
if [[ $EUID == 0 ]]; then
    echo "Run this from your own desktop account without sudo." >&2
    exit 1
fi
for tool in update-mime-database gio; do
    command -v "$tool" >/dev/null || { echo "Missing command: $tool" >&2; exit 1; }
done
is_houdini() {
    [[ -n "$1" && -x "$1/bin/houdini" && ( -r "$1/houdini_setup" || -r "$1/houdini_setup.bash" ) ]]
}
root=${1:-}
if [[ -z "$root" ]]; then
    shopt -s nullglob
    builds=()
    for folder in /opt/hfs* /opt/sidefx/hfs* /opt/sidefx/houdini* /opt/houdini* "$HOME"/hfs* "$HOME"/opt/hfs* "${HFS:-}"; do
        if is_houdini "$folder"; then
            builds+=("$(realpath "$folder")")
        fi
    done
    if (( ${#builds[@]} )); then
        mapfile -t builds < <(printf '%s\n' "${builds[@]}" | sort -Vru)
        root=${builds[0]}
        if (( ${#builds[@]} > 1 )); then
            echo "Choose the Houdini build to use for double-clicks."
            select folder in "${builds[@]}"; do
                if [[ -n "$folder" ]]; then root=$folder; break; fi
            done || exit 1
        fi
    else
        echo 'Houdini was not detected. In Houdini, open Windows > Hscript Textport and type echo $HFS.'
        read -r -p 'Paste the installation folder here (without quotes): ' root
    fi
fi
if ! is_houdini "$root"; then
    echo "No Houdini installation found at $root. No settings changed." >&2
    exit 1
fi
root=$(realpath "$root")
echo "Using $root"
data=${XDG_DATA_HOME:-"$HOME/.local/share"}
apps="$data/applications"
mime=application/x-sidefx-houdini-scene
desktop=local-houdini-scene.desktop
opener="$data/local-houdini-scene/open"
mkdir -p "$apps" "$data/mime/packages" "$(dirname "$opener")"

# Reuse the app icon from the local Houdini installation or its desktop entry.
# GNOME looks up this name for application/x-sidefx-houdini-scene.
icon_name=application-x-sidefx-houdini-scene
theme="$data/icons/hicolor"
if /usr/bin/python3 - "$root" "$theme" "$icon_name" "${2:-}" <<'PY'
import os, re, sys, zipfile
from pathlib import Path

root, theme = map(Path, sys.argv[1:3])
name, override = sys.argv[3:]
data_dirs = [theme.parent.parent, *map(Path, os.getenv("XDG_DATA_DIRS", "/usr/local/share:/usr/share").split(":"))]
try:
    import gi
    gi.require_version("GdkPixbuf", "2.0")
    from gi.repository import GdkPixbuf, GLib
except (ImportError, ValueError):
    GdkPixbuf = None

def resolve(icon):
    path = Path(icon).expanduser()
    if path.is_absolute():
        yield path
    elif "/" not in icon and icon != name and re.fullmatch(r"[\w.-]+", icon):
        for base in data_dirs:
            for suffix in (".svg", ".png", ".xpm", ""):
                filename = icon + suffix
                yield base / "pixmaps" / filename
                yield from sorted((base / "icons").glob("*/*/apps/" + filename), reverse=True)

def candidates():
    if override:
        yield Path(override).expanduser()
        return
    entries = []
    for base in data_dirs:
        for file in (base / "applications").rglob("*.desktop"):
            try:
                entry = file.read_text(errors="replace").split("[Desktop Entry]", 1)[-1].split("\n[", 1)[0]
            except OSError:
                continue
            fields = dict(line.split("=", 1) for line in entry.splitlines() if "=" in line)
            title = fields.get("Name", "").casefold()
            if not re.match(r"^(sidefx )?houdini(\b|fx)", title):
                continue
            if re.search(r"launcher|install|help|license|terminal|shell|engine|scene files|player|command line|viewer|image|server|manager|uninstall|hqueue", title):
                continue
            if fields.get("Icon"):
                entries.append((str(root) not in entry, "fx" not in title, fields["Icon"].strip()))
    for _, _, icon in sorted(entries):
        yield from resolve(icon)
    for icon in ("houdini", "houdinifx", "houdini-fx", "sidefx-houdini", "houdini-indie"):
        yield from resolve(icon)
    # Some installations ship the logo without creating a menu shortcut.
    files = []
    archives = []
    for folder, dirs, names in os.walk(root):
        for filename in names:
            if filename.lower() == "icons.zip":
                archives.append(Path(folder) / filename)
            if re.fullmatch(r"(?:sidefx[-_ ]?)?houdini(?:[-_ ]?(?:fx|logo|icon|app|indie|apprentice|core|[0-9]+(?:x[0-9]+)?))*\.(?:svg|png|xpm|ico)", filename, re.I):
                files.append(Path(folder) / filename)
    yield from sorted(files, key=lambda p: (p.suffix.lower() != ".svg", -p.stat().st_size if p.is_file() else 0))
    for archive in archives:
        try:
            with zipfile.ZipFile(archive) as z:
                for item in z.infolist():
                    if item.file_size < 2000000 and re.fullmatch(r"(?:(?:misc|app|logo)[_-])?houdini(?:[_-]?(?:logo|fx|icon))?\.(?:svg|png)", Path(item.filename).name, re.I):
                        yield (item.filename, z.read(item))
        except (OSError, zipfile.BadZipFile):
            continue

for source in candidates():
    if isinstance(source, tuple):
        label, contents = source
    else:
        try:
            if not source.is_file():
                continue
            label, contents = str(source), source.read_bytes()
        except OSError:
            continue
    if GdkPixbuf:
        try:
            loader = GdkPixbuf.PixbufLoader.new()
            loader.set_size(256, 256)
            loader.write(contents)
            loader.close()
            pixbuf = loader.get_pixbuf()
            if not pixbuf:
                continue
        except GLib.Error:
            continue
        for size in (32, 48, 64, 128, 256):
            dest = theme / f"{size}x{size}" / "mimetypes" / (name + ".png")
            dest.parent.mkdir(parents=True, exist_ok=True)
            pixbuf.scale_simple(size, size, GdkPixbuf.InterpType.HYPER).savev(str(dest), "png", [], [])
    else:
        if contents.startswith(b"\x89PNG\r\n\x1a\n"):
            subdir, ext = "256x256", ".png"
        elif b"<svg" in contents[:4096]:
            subdir, ext = "scalable", ".svg"
        else:
            continue
        dest = theme / subdir / "mimetypes" / (name + ext)
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(contents)
    print("Using Houdini icon from", label)
    break
else:
    sys.exit(1)
PY
then
    touch "$theme"
    if command -v gtk-update-icon-cache >/dev/null; then
        gtk-update-icon-cache -qft "$theme" || echo "Sign out and back in if the icon does not refresh."
    fi
else
    echo "Could not install a new icon. File associations will still be set." >&2
    printf 'To specify a PNG or SVG manually, run bash %q %q "/path/to/icon.png"\n' "$0" "$root" >&2
fi

# Keep the scene filename separate from any arguments used by houdini_setup.
{
    printf '#!/usr/bin/env bash\nbuild=%q\n' "$root"
    cat <<'OPENER'
scene=$1
set --
cd "$build" || { command -v zenity >/dev/null && zenity --error --text="Houdini installation moved. Run the association setup again."; exit 1; }
if [[ -r ./houdini_setup.bash ]]; then
    source ./houdini_setup.bash
else
    source ./houdini_setup
fi
cd "$(dirname -- "$scene")" || exit 1
exec "$build/bin/houdini" "$scene"
OPENER
} > "$opener"
chmod 755 "$opener"

# Keep the active theme's generic binary icon from masking the hicolor icon.
fallback=application-x-generic
if [[ -f "$theme/64x64/mimetypes/$icon_name.png" || -f "$theme/256x256/mimetypes/$icon_name.png" || -f "$theme/scalable/mimetypes/$icon_name.svg" ]]; then
    fallback=$icon_name
fi
cat > "$data/mime/packages/local-houdini-scene.xml" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="application/x-sidefx-houdini-scene">
    <comment>Houdini Scene</comment>
    <generic-icon name="$fallback"/>
    <glob pattern="*.hip" weight="90"/>
    <glob pattern="*.hiplc" weight="90"/>
    <glob pattern="*.hipnc" weight="90"/>
  </mime-type>
</mime-info>
XML
cat > "$apps/$desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Houdini (Scene Files)
Icon=$fallback
Exec="$opener" %f
NoDisplay=true
Terminal=false
MimeType=$mime;
DESKTOP
update-mime-database "$data/mime"
if command -v update-desktop-database >/dev/null; then
    update-desktop-database "$apps"
fi
gio mime "$mime" "$desktop"
echo "Done. Reopen Files and double-click a .hip, .hiplc or .hipnc scene."
echo "Run this setup again to switch to another Houdini build."
