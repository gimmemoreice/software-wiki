# Nuke

[Ubuntu shortcuts and dock icons](linux/linux_desktop_integration.md) · [Script files and icons](linux/linux_desktop_integration.md#script-files-and-icons) · [Nuke Tools](nuke_tools.md) for Write defaults and toolbar commands

[Frame expressions](#frame-expressions) · [Python scripts](#python-scripts)

## Frame expressions

### Loop every seven frames

Enter this in a numeric knob’s expression editor. Frames 1 through 7 return values from 0 to 6, then the sequence repeats.

```text
(frame - 1) % 7
```

## Python scripts

Run these snippets in Nuke’s Script Editor.

### Reload Read nodes

Choose which Read nodes to refresh in the current group. The first script skips selected nodes of other types.

**Selected Read nodes only**

```python
for n in nuke.selectedNodes():
    if n.Class() == "Read":
        n["reload"].execute()
```

**All Read nodes in the current group**

```python
for r in nuke.allNodes("Read"):
    r["reload"].execute()
```

### Set Blur size

Set the size of every Blur node in the current group to 20.

```python
for node in nuke.allNodes('Blur'):
    node['size'].setValue(20)
```

### Disable Crop reformatting

Turn off the reformat option on every Crop node in the current group.

```python
for node in nuke.allNodes('Crop'):
    node['reformat'].setValue(0)
```
