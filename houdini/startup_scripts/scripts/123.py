import hou

if hou.hipFile.isNewFile() and len(hou.node("/obj").children()) == 0:
    hou.playbar.setFrameRange(1001, 1100)
    hou.playbar.setPlaybackRange(1001, 1100)
    hou.setFrame(1001)
    print("Applied default frame range: 1001-1100")
