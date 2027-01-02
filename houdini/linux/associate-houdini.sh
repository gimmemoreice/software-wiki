#!/usr/bin/env bash
# Ubuntu / GNOME. Use Run as a Program in Files or run with Bash.
# With no arguments, select the highest installed build number.
set -euo pipefail
mode=auto
root=
case ${1:-} in
    -h|--help)
        echo "Usage: bash associate-houdini.sh [--list | --choose | INSTALL_FOLDER [ICON]]"
        echo "Run without arguments to associate scenes and set the dock icon for the newest build."
        exit 0 ;;
    --list|--choose) mode=$1 ;;
    -*) echo "Unknown option $1. Run with --help for usage." >&2; exit 2 ;;
    *) root=${1:-} ;;
esac
if (( $# > 2 )) || [[ "$mode" != auto && $# -gt 1 ]]; then
    echo "Unexpected arguments. Run with --help for usage." >&2
    exit 2
fi

is_houdini() {
    [[ -n "$1" && -f "$1/bin/houdini" && -x "$1/bin/houdini" &&
       ( ( -f "$1/houdini_setup.bash" && -r "$1/houdini_setup.bash" ) ||
         ( -f "$1/houdini_setup" && -r "$1/houdini_setup" ) ) ]]
}

# Sort only on the numeric version, never the parent directory or install time.
# Resolve aliases before deduplicating. Don't source setup files during discovery.
detect_builds() (
    shopt -s nullglob nocaseglob nocasematch
    local base parent folder path leaf version
    local -a folders=()
    local -A seen=()
    for base in "$HOME/Applications" /opt /usr/local "$HOME/opt" "$HOME/.local/opt" "$HOME"; do
        for parent in "$base" "$base/sidefx" "$base/SideFX"; do
            folders+=("$parent"/hfs* "$parent"/houdini* \
                      "$parent"/{Houdini,houdini}/{hfs*,houdini*,[0-9]*})
        done
    done
    folders+=("${HFS:-}")
    for folder in "${folders[@]}"; do
        is_houdini "$folder" || continue
        path=$(realpath -- "$folder") || continue
        [[ -z "${seen[$path]:-}" && "$path" != *$'\n'* ]] || continue
        seen[$path]=1
        version=0
        for leaf in "${path##*/}" "${folder##*/}"; do
            if [[ "$leaf" =~ ^((hfs|houdini)[[:space:]_-]*)?([0-9]+\.[0-9]+(\.[0-9]+)*)($|[-_[:space:]]) ]]; then
                version=${BASH_REMATCH[3]}
                break
            fi
        done
        printf '%s\t%s\n' "$version" "$path"
    done | LC_ALL=C sort -s -k1,1Vr | cut -f2-
)

select_build() {
    if [[ "$mode" == --choose && ${#builds[@]} -gt 1 ]]; then
        if "$gui"; then
            root=$(zenity --list --title="$title" --width=520 --height=300 \
                --text="Choose the Houdini build to open scenes with." \
                --column="Installation folder" "${builds[@]}") || exit 0
            [[ -n "$root" ]] || exit 0
        else
            echo "Choose the Houdini build to use for double-clicks."
            select folder in "${builds[@]}"; do
                if [[ -n "$folder" ]]; then root=$folder; break; fi
            done
            [[ -n "$root" ]] || exit 1
        fi
    elif [[ -z "$root" ]]; then
        root=${builds[0]:-}
    fi
    if [[ -z "$root" ]]; then
        if "$gui"; then
            root=$(zenity --file-selection --directory --filename=/opt/ \
                --title="Choose your Houdini installation folder") || exit 0
        else
            echo 'Houdini was not detected. In Houdini, open Windows > Hscript Textport and type echo $HFS.'
            read -r -p 'Paste the installation folder here (without quotes): ' root || fail 'No installation selected. No settings changed.'
        fi
    fi
    if ! is_houdini "$root"; then
        fail "No Houdini installation found at $root. Choose the folder containing bin/houdini. No settings changed."
    fi
    root=$(realpath -- "$root")
    echo "Using $root"
}

failure="Setup could not finish. Check that your account can write to its application and icon folders."
report_failure() {
    if (( $? != 0 )) && "$gui"; then
        zenity --error --title="$title" --no-markup --text="$failure" || true
    fi
}
fail() {
    failure=$1
    echo "$failure" >&2
    exit 1
}

# Icon lookup and dock setup use the same desktop entry reader. Run each
# task separately so a missing icon never prevents file associations.
desktop_task() {
    /usr/bin/python3 - "$root" "$data" "$desktop" "$icon_name" "$@" <<'PY'
import json
import os
import re
import sys
import tempfile
import zipfile
from pathlib import Path

root, data = map(Path, sys.argv[1:3])
scene_id, name, task, value = sys.argv[3:]
apps = data / "applications"
theme = data / "icons/hicolor"
dirs = os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
data_dirs = [data, *map(Path, dirs.split(":"))]
state = data / "local-houdini-scene" / "dock.json"


def desktop_entries(*, icons=False):
    # Icons can also come from nested or hidden launchers. For the dock,
    # the first entry with a given desktop ID shadows all later copies.
    seen = {scene_id}
    for base in data_dirs:
        if not icons and not base.is_absolute():
            continue
        folder = base / "applications"
        files = folder.rglob("*.desktop") if icons else sorted(folder.glob("*.desktop"))
        for file in files:
            if not icons:
                if file.name in seen:
                    continue
                seen.add(file.name)
            try:
                text = file.read_text(encoding="utf-8", errors="replace" if icons else "strict")
            except (OSError, UnicodeError):
                continue
            section = re.search(r"(?ms)^\[Desktop Entry\][ \t]*\n(.*?)(?=^\[|\Z)", text)
            if not section and not icons:
                continue
            entry = section[1] if section else text.split("\n[", 1)[0]
            fields = dict(re.findall(r"(?m)^([\w-]+)=(.*)$", entry))
            yield file, text, section, fields, fields.get("Name", "").casefold()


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


def bundled_icons():
    # Some installations ship the logo without creating a menu shortcut.
    files = []
    archives = []
    for folder, _, names in os.walk(root):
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


def candidates(override):
    if override:
        yield Path(override).expanduser()
        return
    current, others = [], []
    for _, text, section, fields, title in desktop_entries(icons=True):
        if not re.match(r"^(sidefx )?houdini(\b|fx)", title):
            continue
        if re.search(r"launcher|install|help|license|terminal|shell|engine|scene files|player|"
                     r"command line|viewer|image|server|manager|uninstall|hqueue", title):
            continue
        if fields.get("Icon"):
            entry = section[1] if section else text
            group = current if str(root) in entry else others
            group.append(("fx" not in title, fields["Icon"].strip()))
    for _, icon in sorted(current):
        yield from resolve(icon)
    yield from bundled_icons()
    # Only fall back to shared icons and other builds after checking this one.
    for icon in ("houdini", "houdinifx", "houdini-fx", "sidefx-houdini", "houdini-indie"):
        yield from resolve(icon)
    for _, icon in sorted(others):
        yield from resolve(icon)


def icon_path(folder, ext):
    dest = theme / folder / "mimetypes" / (name + ext)
    dest.parent.mkdir(parents=True, exist_ok=True)
    return dest


def save_icon(contents):
    if GdkPixbuf:
        try:
            loader = GdkPixbuf.PixbufLoader.new()
            loader.set_size(256, 256)
            loader.write(contents)
            loader.close()
            pixbuf = loader.get_pixbuf()
            if not pixbuf:
                return False
        except GLib.Error:
            return False
        for size in (32, 48, 64, 128, 256):
            dest = icon_path(f"{size}x{size}", ".png")
            pixbuf.scale_simple(size, size, GdkPixbuf.InterpType.HYPER).savev(str(dest), "png", [], [])
    else:
        if contents.startswith(b"\x89PNG\r\n\x1a\n"):
            subdir, ext = "256x256", ".png"
        elif b"<svg" in contents[:4096]:
            subdir, ext = "scalable", ".svg"
        else:
            return False
        icon_path(subdir, ext).write_bytes(contents)
    return True


def install_icon(override):
    for source in candidates(override):
        if isinstance(source, tuple):
            label, contents = source
        else:
            try:
                if not source.is_file():
                    continue
                label, contents = str(source), source.read_bytes()
            except OSError:
                continue
        if save_icon(contents):
            print("Using Houdini icon from", label)
            return
    sys.exit(1)


def write(path, text):
    if path.is_symlink():
        sys.exit(f"Refusing to replace symlink {path}")
    with tempfile.TemporaryDirectory(dir=path.parent) as tmp:
        new = Path(tmp) / path.name
        new.write_text(text, encoding="utf-8")
        new.chmod(path.stat().st_mode & 0o777 if path.exists() else 0o644)
        new.replace(path)


def select_launcher():
    version = re.search(r"\d+\.\d+\.\d+", root.name)
    vendor_id = f"com.sidefx.houdini{version.group()}.desktop" if version else None
    choices = []
    for file, text, section, fields, title in desktop_entries():
        if (fields.get("Type") != "Application" or fields.get("Hidden") == "true"
                or fields.get("NoDisplay") == "true" or not fields.get("Exec")):
            continue
        if not re.match(r"^(sidefx )?houdini(?:\s*fx)?(?:\s|\d|$)", title):
            continue
        if re.search(r"launcher|help|engine|license|indie|core|apprentice|viewer|server|install|shell|terminal|debug|education", title):
            continue
        # Match the actual program path, including commands wrapped in a terminal.
        command = fields["Exec"]
        direct = re.search(re.escape(str(root)) + r"""/bin/houdini(?:fx)?(?=["'\s]|$)""", command)
        if direct or file.name == vendor_id:
            choices.append(((not direct, file.name != vendor_id, "fx" not in title),
                            file.name, text, section, fields))
    return min(choices, key=lambda item: item[:2]) if choices else None


def set_field(section, key, value):
    pattern = rf"(?m)^{key}=.*$"
    line = f"{key}={value}"
    if re.search(pattern, section):
        return re.sub(pattern, lambda _: line, section)
    return section.rstrip("\n") + "\n" + line + "\n"


def configure_dock(icon):
    wmclass = os.environ.get("HOUDINI_WM_CLASS", "").strip() or "Houdini FX"
    if any(c in wmclass for c in "\r\n"):
        sys.exit("Invalid window class.")
    match = select_launcher()
    target = apps / (match[1] if match else scene_id)
    previous = json.loads(state.read_text()) if state.exists() else {}
    # Restore only our unchanged override when switching builds.
    if previous and previous["id"] != target.name:
        old = apps / previous["id"]
        if old.parent == apps and old.suffix == ".desktop" and old.is_file() and not old.is_symlink():
            if old.read_text() != previous["installed"]:
                print(f"Kept edited launcher {old}. Check for a conflicting StartupWMClass.")
            elif previous["original"] is None:
                old.unlink()
            else:
                write(old, previous["original"])
        state.unlink()
        previous = {}

    if match:
        _, _, text, section, fields = match
        part = set_field(section[1], "StartupWMClass", wmclass)
        command = fields["Exec"]
        dock = f'"{state.parent / "dock"}" '
        # Migrate the previous guide's explicit terminal shortcut without nesting it.
        direct = re.sub(r'^(?:/usr/bin/)?gnome-terminal\s+.*?--\s+', '', command)
        binary = re.escape(str(root)) + r'/bin/houdini(?:fx)?'
        if re.match(rf'^(?:"{binary}"|{binary})(?:\s|$)', direct):
            part = set_field(part, "Exec", dock + direct)
            part = set_field(part, "Terminal", "false")
        elif not command.startswith(dock):
            print("Kept custom launcher command. Automatic dock console requires a direct Houdini command.")
        value = fields.get("Icon", "").strip()
        if icon != "application-x-generic" and (not value or value == "application-x-generic"
                or (value.startswith("/") and not Path(value).is_file())):
            part = set_field(part, "Icon", icon)
        updated = text[:section.start(1)] + part + text[section.end(1):]
        if updated != text:
            original = text if target.exists() else None
            if previous and previous["installed"] == original:
                original = previous["original"]
            if original is not None:
                with tempfile.NamedTemporaryFile("w", dir=state.parent, prefix="launcher-",
                                                 suffix=".bak", delete=False) as backup:
                    backup.write(original)
            write(target, updated)
            write(state, json.dumps(dict(id=target.name, original=original, installed=updated)))
    else:
        # No matching menu entry. Let the existing scene opener also start an empty session.
        text = target.read_text().replace("Name=Houdini (Scene Files)", "Name=Houdini FX")
        write(target, text.replace("NoDisplay=true", f"StartupWMClass={wmclass}"))
    print(f"Dock launcher is {target} ({wmclass}). Restart Houdini to apply.")


if task == "icon":
    try:
        import gi
        gi.require_version("GdkPixbuf", "2.0")
        from gi.repository import GdkPixbuf, GLib
    except (ImportError, ValueError):
        GdkPixbuf = None
    install_icon(value)
else:
    configure_dock(value)
PY
}

choose_icon() {
    local file
    "$gui" || return 1
    file=$(zenity --file-selection --title="Choose a Houdini icon or cancel to skip" \
        --file-filter="Icons | *.png *.svg *.PNG *.SVG") || return 1
    [[ -n "$file" ]] && desktop_task icon "$file"
}

setup_icon() {
    icon_note=""
    if desktop_task icon "$1" || choose_icon; then
        touch "$theme"
        if command -v gtk-update-icon-cache >/dev/null; then
            gtk-update-icon-cache -qft "$theme" || echo "Sign out and back in if the icon does not refresh."
        fi
    else
        icon_note=" No new icon was installed."
        echo "Could not install a new icon. File associations will still be set." >&2
        printf 'To specify a PNG or SVG manually, run bash %q %q "/path/to/icon.png"\n' "$0" "$root" >&2
    fi
}

# Embed the same terminal helper in both generated scripts. If the terminal
# is unavailable or fails to start, the caller continues with a direct launch.
try_console() {
    command -v gnome-terminal >/dev/null || return 0
    if gnome-terminal --window --title="Houdini Console" -- "$@"; then
        exit 0
    fi
    echo "Could not open GNOME Terminal. Launching Houdini directly." >&2
}

write_launchers() {
    local dock="$data/local-houdini-scene/dock"
    {
        printf '#!/usr/bin/env bash\nbuild=%q\n' "$root"
        declare -f try_console
        cat <<'OPENER'
scene=${1:-}
# Set up Houdini inside the new terminal, with no scene arguments visible to setup.
console=${2:-}
if [[ "$console" != --console ]]; then
    try_console "$0" "$scene" --console
fi
set --
cd "$build" || { command -v zenity >/dev/null && zenity --error --text="Houdini installation moved. Run the association setup again."; exit 1; }
if [[ -f ./houdini_setup.bash && -r ./houdini_setup.bash ]]; then
    source ./houdini_setup.bash
else
    source ./houdini_setup
fi
args=()
[[ "$console" == --console ]] && args+=(-foreground)
if [[ -n "$scene" ]]; then
    cd "$(dirname -- "$scene")" || exit 1
    args+=("$scene")
else
    cd "$HOME" || exit 1
fi
exec "$build/bin/houdini" "${args[@]}"
OPENER
    } > "$opener"

    {
        echo '#!/usr/bin/env bash'
        declare -f try_console
        cat <<'DOCK'
foreground=(-foreground)
for arg in "$@"; do
    [[ "$arg" == -foreground ]] && foreground=()
done
try_console "$1" "${foreground[@]}" "${@:2}"
exec "$@"
DOCK
    } > "$dock"
    chmod 755 "$opener" "$dock"
}

write_associations() {
    # Keep the active theme's generic binary icon from masking the hicolor icon.
    fallback=application-x-generic
    local path
    for path in "$theme"/{64x64,256x256}/mimetypes/"$icon_name.png" "$theme/scalable/mimetypes/$icon_name.svg"; do
        if [[ -f "$path" ]]; then fallback=$icon_name; break; fi
    done
    cat > "$data/mime/packages/local-houdini-scene.xml" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="$mime">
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
}

finish_setup() {
    if dock_note=$(desktop_task dock "$fallback"); then
        echo "$dock_note"
    else
        dock_note="Dock setup failed. See the manual StartupWMClass steps in the wiki."
        echo "$dock_note" >&2
    fi

    update-mime-database "$data/mime"
    if command -v update-desktop-database >/dev/null; then
        update-desktop-database "$apps"
    fi
    gio mime "$mime" "$desktop"
    if "$gui"; then
        zenity --info --title="$title" --no-markup --text="Houdini will open .hip, .hiplc and .hipnc scenes using $root.$icon_note $dock_note Reopen Files and double-click a scene to try it." || true
    fi
    echo "Done. Reopen Files and double-click a .hip, .hiplc or .hipnc scene."
    echo "After updating Houdini, rerun this script to use the newest build."
}

builds=()
if [[ -z "$root" ]]; then
    mapfile -t builds < <(detect_builds)
    if [[ "$mode" == --list ]]; then
        if (( ${#builds[@]} == 0 )); then
            echo "No Houdini installations detected." >&2
            exit 1
        fi
        printf '%s\n' "${builds[@]}"
        exit 0
    fi
fi
gui=false
title="Houdini desktop setup"
if [[ ! -t 0 && -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    if command -v zenity >/dev/null; then
        gui=true
    elif command -v gnome-terminal >/dev/null; then
        # Keep prompts and output visible on desktops without Zenity.
        exec gnome-terminal --title="$title" -- bash -c '
            bash "$@"
            read -r -p "Press Enter to close." _
        ' bash "$(realpath "$0")" "$@"
    fi
fi
trap report_failure EXIT
if [[ $EUID == 0 ]]; then
    fail "Run this from your own desktop account without sudo."
fi
for tool in update-mime-database gio; do
    command -v "$tool" >/dev/null || fail "Missing command: $tool"
done
select_build

data=${XDG_DATA_HOME:-"$HOME/.local/share"}
apps="$data/applications"
mime=application/x-sidefx-houdini-scene
desktop=local-houdini-scene.desktop
opener="$data/local-houdini-scene/open"
mkdir -p "$apps" "$data/mime/packages" "$(dirname "$opener")"

icon_name=application-x-sidefx-houdini-scene
theme="$data/icons/hicolor"
setup_icon "${2:-}"
write_launchers
write_associations
finish_setup
