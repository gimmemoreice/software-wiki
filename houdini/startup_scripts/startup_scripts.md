# Startup Scripts

- [123.py](scripts/123.py) sets the frame and playback ranges to 1001–1100 and moves the playhead to 1001 when Houdini starts with a new scene and no nodes in `/obj`. Opening an existing HIP file directly skips this script.
- [ready.py](python3.xxlibs/ready.py) enables autosave and imports the cleanup module once at startup, including when you open an existing HIP file directly.
- [cleanup_autosaves.py](python3.xxlibs/cleanup_autosaves.py) registers a callback that runs after each save. It keeps the 10 most recently modified autosaves (`*_auto*.hip*`) and 10 most recently modified backups (`*_bak*.hip*`) in `$HIP/backup`. It prints deletion counts and errors to the console.

> **Warning:** Cleanup permanently deletes older matching files across the entire backup folder. Scenes sharing that folder share both limits.

## Installation

Run this in Houdini’s Python Shell to find your user preferences folder and the Python version bundled with your build.

```python
import hou
import sys

print(hou.getenv("HOUDINI_USER_PREF_DIR"))
print(sys.version)
```

Choose the folder that matches the Python version. Replace `python3.xxlibs` with that folder name when copying the files.

| Houdini | Python | Folder |
| --- | --- | --- |
| 21.0 | 3.11 | `python3.11libs` |
| 22.0 | 3.13 | `python3.13libs` |
| 22.0 (alternative build) | 3.11 | `python3.11libs` |

For example, a Houdini 21.0 installation on Windows would look like this.

```text
Documents/houdini21.0/
├── scripts/
│   └── 123.py
└── python3.11libs/
    ├── ready.py
    └── cleanup_autosaves.py
```

Copy the three files into your preferences folder as shown above, creating folders as needed. If you already have a `123.py` or `ready.py`, back it up and merge the corresponding code. Houdini runs only the first `123.py` it finds on its search path.

Restart Houdini with an empty scene to check the timeline. To test cleanup, use a separate project with disposable backups.

## Customization

| Setting | Default | Where to change it |
| --- | --- | --- |
| Frame range | 1001–1100 | Update both ranges, the starting frame and the printed message in `123.py`. |
| Autosaves to keep | 10 | Change `autosave_files[10:]` in `cleanup_autosaves.py`. |
| Backups to keep | 10 | Change `bak_files[10:]` in `cleanup_autosaves.py`. |
