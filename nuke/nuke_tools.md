# Nuke Tools

[Installation](#installation) · [Write defaults](#write-defaults) · [EXR Split](#exr-split) · [Reload All](#reload-all) · [Version Up](#version-up)

## Installation

Use a Python 3 build of Nuke with PySide2 or PySide6.

1. Close Nuke. Download and extract the wiki or clone it into a local or shared folder that Nuke can access.

   ```sh
   git clone https://github.com/gimmemoreice/software-wiki.git
   ```

2. **For installation, edit only your personal `.nuke/init.py`.** Create the folder and file if needed.

   - **Windows** `%USERPROFILE%\.nuke\init.py`
   - **macOS and Linux** `~/.nuke/init.py`

3. Append these lines to your personal `.nuke/init.py`, keeping any existing code. Replace the example path with the absolute path to the [nuke_tools](nuke_tools/) folder inside the wiki. Use forward slashes, including on Windows.

   ```python
   import nuke
   nuke.pluginAddPath("/path/to/software-wiki/nuke/nuke_tools")
   ```

   Leave the downloaded [init.py](nuke_tools/init.py) and [menu.py](nuke_tools/menu.py) untouched. Nuke runs both automatically when you add the folder to its plug-in path. Do not copy them into `.nuke`. The folder you point to must contain [init.py](nuke_tools/init.py), [menu.py](nuke_tools/menu.py) and the [scripts](nuke_tools/scripts/) folder. Both Read tools require [nuke_sequence_utils.py](nuke_tools/scripts/nuke_sequence_utils.py).

4. Start Nuke and check that **Nuke Tools** appears on the **Nodes** toolbar with all three commands.

The plugin also changes [Write defaults](#write-defaults) for new nodes. Test on a copy of a comp first. Each command groups its node edits into one undo step.

## Write defaults

Installation also changes newly created Write nodes. Save the comp first. Each new Write defaults to a MOV named after the comp in a `render` folder one level above the comp directory. Multiple Writes can target the same file, so check each output path before rendering.

The callback enables directory creation and requests H.264, High 4:2:0 8-bit and Output - Rec.709 where available. Check codec and color settings against your Nuke build and color configuration. If you want the toolbar without the Write defaults, use a private copy of the tools. In that copy, comment out the final `nuke.addOnUserCreate` line in the tools’ [init.py](nuke_tools/init.py) and restart.

## EXR Split

Select one multilayer Read and choose **EXR Split**. Filter the pass list, check the layers you want and click **Create Nodes**. Select All and Clear All affect visible items only. Hidden checked layers are included. Each pass gets a Dot, a Shuffle and a Remove that keeps RGBA.

[EXR Split script](nuke_tools/scripts/exr_split.py)

## Reload All

Choose **Read Node - Reload All** to refresh Reads in the current group. For matching sequences, the tool replaces both the original and working frame ranges with the lowest and highest frames on disk. This can reset manual trims. Gaps are included in the range.

Both Read tools match exact widths for `####` and `%04d`, and variable widths for `%d`. Use positive or zero frame numbers.

[Reload All script](nuke_tools/scripts/read_node_reload_all.py)

## Version Up

Choose **Read Node - Version Up** to scan Reads in the current group. The tool looks for the first separate version token, such as `v001` in `shot_v001`, and checks newer siblings from highest to lowest. Matching version tokens farther down the path change together. Other version numbers stay intact. Dynamic paths are skipped.

All proposed updates start selected. Select the rows to change and click **Update Selected**. If the original extension is missing, a single matching alternative format can be proposed. Check colorspace, premultiplication and frame range after a format change. A matching frame confirms a sequence exists but does not guarantee it is complete.

[Version Up script](nuke_tools/scripts/read_node_version_up.py)
