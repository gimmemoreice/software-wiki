# Software Wiki

A personal collection of expressions, scripts and workflow notes for DESIGN and VFX. 

> **This is a WIP** - Some project files coming soon.

## Software

| Software | What's inside |
| --- | --- |
| [After Effects](aftereffects/aftereffects_index.md) | Expressions for motion, tracking, text, timing and color, plus background rendering |
| [Blender](blender/blender.md) | Relative output paths and batch rendering |
| [Cinema 4D](c4d/c4d_index.md) | Numeric fields, MoGraph formulas, generative splines and Python tags |
| [DaVinci Resolve](davinci_resolve/davinci_resolve.md) | Cinema 4D motion vectors and posterized time |
| [FFmpeg](ffmpeg/ffmpeg.md) | Image sequences, video conversion and resizing |
| [Git](git/git.md) | Setup, daily workflow, branches, undoing changes and resyncing after a history rewrite |
| [Houdini](houdini/houdini_index.md) | Parameter expressions, VEX wrangles, Python, rendering and TOPs |
| [Nuke](nuke/nuke.md) | Frame loops and Python for selected nodes |

## System tools

- [Windows](os/os_windows.md) — Command Prompt, startup shortcuts and PowerShell timestamps
- [macOS](os/os_mac.md) — Network, application and disk commands
- [Regular expressions](os/regex.md) — Match text between or after characters

## Clone the wiki without project folders

Run these commands in PowerShell from the folder where you want to create `software-wiki`. Git skips the contents of every `projects` folder, including those inside individual software folders.

```powershell
git clone --filter=blob:none --no-checkout https://github.com/gimmemoreice/software-wiki.git
cd software-wiki
git sparse-checkout set --no-cone '/*' '!**/projects/'
git checkout main
```

Use `git pull` for updates. The exclusions stay in effect. To download all tracked files in the current version later, run `git sparse-checkout disable`.

See the [Git cheat sheet](git/git.md#exclude-folders-before-the-first-checkout) for details and more options.
