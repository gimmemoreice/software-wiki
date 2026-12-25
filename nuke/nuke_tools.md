# Nuke Tools

[Installation](#installation) · [Write defaults](#write-defaults) · [EXR Split](#exr-split) · [Reload All](#reload-all) · [Version Up](#version-up)

## Installation

Copy this folder to `~/.nuke/wiki_tools`, keeping [init.py](init.py), [menu.py](menu.py) and the [scripts](scripts/) folder together. Both Read tools require [nuke_sequence_utils.py](scripts/nuke_sequence_utils.py). Use a Python 3 build of Nuke with PySide2 or PySide6.

Add this line to your existing `~/.nuke/init.py`, creating the file if needed. Keep your existing startup code.

```python
import nuke
nuke.pluginAddPath("./wiki_tools")
```

Restart Nuke and open **Nuke Tools** in the Nodes toolbar. Test on a copy of a comp first. Each command groups its node edits into one undo step.

## Write defaults

Installation also changes newly created Write nodes. Save the comp first. Each new Write defaults to a MOV named after the comp in a `render` folder one level above the comp directory. Multiple Writes can target the same file, so check each output path before rendering.

The callback enables directory creation and requests H.264, High 4:2:0 8-bit and Output - Rec.709 where available. Check codec and color settings against your Nuke build and color configuration. To keep only the toolbar, comment out the final `nuke.addOnUserCreate` line in the tools’ [init.py](init.py) and restart.

## EXR Split

Select one multilayer Read and choose **EXR Split**. Filter the pass list, check the layers you want and click **Create Nodes**. Select All and Clear All affect visible items only. Hidden checked layers are included. Each pass gets a Dot, a Shuffle and a Remove that keeps RGBA.

[EXR Split script](scripts/exr_split.py)

## Reload All

Choose **Read Node - Reload All** to refresh Reads in the current group. For matching sequences, the tool replaces both the original and working frame ranges with the lowest and highest frames on disk. This can reset manual trims. Gaps are included in the range.

Both Read tools match exact widths for `####` and `%04d`, and variable widths for `%d`. Use positive or zero frame numbers.

[Reload All script](scripts/read_node_reload_all.py)

## Version Up

Choose **Read Node - Version Up** to scan Reads in the current group. The tool looks for the first separate version token, such as `v001` in `shot_v001`, and checks newer siblings from highest to lowest. Matching version tokens farther down the path change together. Other version numbers stay intact. Dynamic paths are skipped.

All proposed updates start selected. Select the rows to change and click **Update Selected**. If the original extension is missing, a single matching alternative format can be proposed. Check colorspace, premultiplication and frame range after a format change. A matching frame confirms a sequence exists but does not guarantee it is complete.

[Version Up script](scripts/read_node_version_up.py)

The Python tools and this guide are covered by the [MIT license](LICENSE-tools.txt).
