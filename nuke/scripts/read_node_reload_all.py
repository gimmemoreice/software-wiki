import nuke
from nuke_sequence_utils import get_sequence_range


def run():
    reads = nuke.allNodes("Read")
    if not reads:
        nuke.message("No Read nodes found in the current group.")
        return

    updated = 0
    errors = []
    undo = nuke.Undo()
    undo.begin("Reload All Reads")
    try:
        for node in reads:
            try:
                path = nuke.filename(node)
                if not path:
                    continue
                first, last = get_sequence_range(path)
                keys = ("first", "last", "origfirst", "origlast")
                before = [node[key].value() for key in keys]
                node["reload"].execute()
                if first is not None:
                    values = (first, last, first, last)
                elif node["origlast"].value() <= 1 and before[-1] > 1:
                    values = before
                else:
                    values = ()
                for key, value in zip(keys, values):
                    node[key].setValue(value)
                updated += 1
            except (OSError, RuntimeError) as exc:
                errors.append(f"{node.name()}: {exc}")
    finally:
        undo.end()
    nuke.message("\n".join([f"Reloaded {updated} Read node(s)."] + errors))
