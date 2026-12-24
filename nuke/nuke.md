### Loop every 7 frames
`(frame - 1) % 7`

### Reload selected Read nodes
```
for n in nuke.selectedNodes():
    if n.Class() == "Read":
        n["reload"].execute()
```

### Reload all Read nodes in the current group
```
for r in nuke.allNodes("Read"):
    r["reload"].execute()
```

### Set the size of all Blur nodes in the current group to 20
```
for node in nuke.allNodes('Blur'):
    node['size'].setValue(20)
```

### Disable reformatting on all Crop nodes in the current group
```
for node in nuke.allNodes('Crop'):
    node['reformat'].setValue(0)
```