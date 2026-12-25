import nuke
import exr_split
import read_node_reload_all
import read_node_version_up

tools = nuke.menu("Nodes").addMenu("Nuke Tools")
tools.addCommand("Read Node - Reload All", read_node_reload_all.run)
tools.addCommand("Read Node - Version Up", read_node_version_up.run)
tools.addCommand("EXR Split", exr_split.run)
