# Nuke

## Loop every seven frames

Enter this in a numeric knob’s expression editor. Frames 1–7 return 0–6, then the sequence repeats.

```text
(frame - 1) % 7
```

## Python scripts

Run these snippets in Nuke’s Script Editor.

### Reload selected Read nodes

Refresh the source footage of selected Read nodes. Other selected node types are skipped.

```python
for n in nuke.selectedNodes():
    if n.Class() == "Read":
        n["reload"].execute()
```

### Reload all Read nodes

Refresh every Read node in the current group, including unselected nodes.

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
