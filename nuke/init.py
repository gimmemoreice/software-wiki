import nuke

nuke.pluginAddPath('./scripts')

# Write node default settings
def writeDefaults():
    n = nuke.thisNode()
    n["file"].setValue("[file dirname [value root.name]]/../render/[file rootname [file tail [value root.name]]].mov")
    n["create_directories"].setValue(True)
    for key, value in (
        ("file_type", "mov"),
        ("mov64_codec", "h264"),
        ("mov_h264_codec_profile", "High 4:2:0 8-bit"),
        ("colorspace", "Output - Rec.709"),
    ):
        knob = n.knob(key)
        if knob is None:
            continue
        try:
            knob.setValue(value)
        except (ValueError, TypeError, RuntimeError):
            nuke.tprint("Write default unavailable: " + key + " = " + value)


nuke.addOnUserCreate(writeDefaults, nodeClass="Write")
