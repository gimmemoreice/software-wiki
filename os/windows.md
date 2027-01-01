# Windows

[Software Wiki](../README.md) · [Linux](linux.md) · [macOS](macos.md)

## Scripts and workflows

| Tool | Windows guide |
| --- | --- |
| FFmpeg | [Drag files onto a batch script](../ffmpeg/ffmpeg_batch_files.md) · [Convert MOV files recursively](../ffmpeg/ffmpeg.md#convert-mov-files-recursively-on-windows) |
| Project folders | [Create folder templates for solo, post-production or animation projects](project_templates/project_folder_templates.md) |
| After Effects | [Render from Command Prompt](../after_effects/background_rendering.md#render-from-windows-command-prompt) |
| Blender | [Batch render files and scenes](../blender/blender.md#batch-rendering-on-windows) |
| DaVinci Resolve | [Install the MediaIn to Loader script](../davinci_resolve/davinci_resolve.md#convert-mediain-nodes-to-loaders) |
| Houdini | [Install startup scripts](../houdini/startup_scripts/startup_scripts.md#installation) |
| Nuke | [Set up Nuke Tools](../nuke/nuke_tools.md#installation) |

## System tools

[Shutdown](#schedule-a-shutdown) · [End a process](#end-a-process-by-id) · [Startup folder](#open-the-startup-folder) · [File timestamps](#change-file-timestamps-in-powershell)

### Schedule a shutdown

Run in Command Prompt to shut down in one hour (3,600 seconds). Save your work first because Windows can force applications to close. To cancel a pending shutdown, run `shutdown /a`.

```bat
shutdown -s -t 3600
```

### End a process by ID

In Command Prompt, replace `pid_number` with the target process ID from Task Manager.

```bat
taskkill /PID pid_number
```

### Open the Startup folder

Press **Win + R**, enter the following command and press **Enter** to open the current user’s Startup folder.

```text
shell:startup
```

### Change file timestamps in PowerShell

Replace the file path and timestamps with your own. Run `Get-Item` first to select the file, then run only the timestamp commands you need in the same PowerShell session.

```powershell
# Select the file
$f = Get-Item "C:/Users/<USER>/path/filename.ext"

# Set creation time
$f.CreationTime = "2025-04-18 11:41:09"

# Set last modified time
$f.LastWriteTime = "2025-04-18 14:34:13"

# Set last accessed time
$f.LastAccessTime = "2025-04-18 14:34:13"
```
