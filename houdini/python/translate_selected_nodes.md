# Translate Selected Nodes

Run in Houdini’s Python shell or a shelf tool to move selected nodes one unit along Y. Edit `delta` to change the offset. The script writes to `t` and reports nodes without that parameter.

```python
import hou

# Define how much to move (X, Y, Z)
delta = hou.Vector3(0, 1, 0)  # e.g., move 1 unit in Y

# Get selected nodes
selected_nodes = hou.selectedNodes()

for node in selected_nodes:
    # Check if this node has a 't' (translate) parameter tuple
    if node.parmTuple("t"):
        curr = node.parmTuple("t").eval()
        new = [curr[0] + delta[0], curr[1] + delta[1], curr[2] + delta[2]]
        node.parmTuple("t").set(new)
    else:
        print(f"Node {node.name()} has no translate parameter 't'")
```
