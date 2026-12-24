### Loop every 7 frames
`(frame - 1) % 7`

### Set value all selected nodes
```
for n in nuke.selectedNodes():
    if n.Class() == "Read":
        n["reload"].execute()
```

### Reload all read nodes
```
for r in nuke.allNodes("Read"):
    r["reload"].execute()
```

### Blur
```
for node in nuke.allNodes('Blur'):
    node['size'].setValue(20)
```

### CROP
```
for node in nuke.allNodes('Crop'):
    node['reformat'].setValue(0)
```