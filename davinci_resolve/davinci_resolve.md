# DaVinci Resolve

[Install Resolve on Ubuntu](linux/linux_desktop_integration.md) · [Fix the dock icon](linux/linux_desktop_integration.md#fix-the-dock-icon)

## Convert MediaIn nodes to Loaders

This script replaces selected MediaIn nodes that have a file path with Loader nodes named after the source files. Using Loaders can improve playback performance in Fusion.

On Windows, save [convert_mediain_to_loader.lua](convert_mediain_to_loader.lua) in the following folder.

```text
C:\ProgramData\Blackmagic Design\DaVinci Resolve\Fusion\Scripts\
```

Restart Resolve and save a copy of your composition. On the Fusion page, select only the MediaIn nodes you want to replace and run **convert_mediain_to_loader** from **Workspace → Scripts**. Leave MediaOut unselected. The script deletes the original nodes, so check the downstream connections and frame timing afterward.

## Cinema 4D motion vector channel

In a Custom Tool channel expression, subtract 0.5 from values of `c1` above 0.5 and return zero otherwise. This discards the negative half of a centered vector channel. Use it only when you want the positive component.

```text
if (c1 > 0.5, c1 - 0.5, c1-c1)
```

## Posterize time

Use on a frame-based source time control to hold each sampled frame for 12 frames. Frames 0 through 11 sample frame 0, frames 12 through 23 sample frame 12, and so on.

```text
floor(time/12)*12
```
