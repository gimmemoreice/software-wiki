import re
import traceback
import nuke

try:
    from PySide2 import QtCore, QtWidgets
except ImportError:
    from PySide6 import QtCore, QtWidgets


# ---------------- UI DIALOG ----------------
class PassSelectorDialog(QtWidgets.QDialog):
    """Clean dialog to pick which EXR layers to extract with search and batch toggles."""

    def __init__(self, layers, parent=None):
        super(PassSelectorDialog, self).__init__(parent)
        self.setWindowTitle("Extract EXR Passes")
        self.resize(360, 480)

        layout = QtWidgets.QVBoxLayout(self)

        # 1. Search / Filter bar
        self.filter_edit = QtWidgets.QLineEdit(self)
        self.filter_edit.setPlaceholderText("Filter passes (e.g. diff, spec)...")
        self.filter_edit.textChanged.connect(self.filter_items)
        layout.addWidget(self.filter_edit)

        # 2. Layer Checklist
        self.list_widget = QtWidgets.QListWidget(self)
        self.list_widget.setSelectionMode(QtWidgets.QAbstractItemView.ExtendedSelection)

        for layer in layers:
            item = QtWidgets.QListWidgetItem(layer, self.list_widget)
            item.setFlags(item.flags() | QtCore.Qt.ItemIsUserCheckable)
            item.setCheckState(QtCore.Qt.Checked)

        layout.addWidget(self.list_widget)

        # 3. Quick selection buttons
        btn_layout = QtWidgets.QHBoxLayout()
        select_all_btn = QtWidgets.QPushButton("Select All")
        select_all_btn.clicked.connect(lambda: self.toggle_all(QtCore.Qt.Checked))
        clear_all_btn = QtWidgets.QPushButton("Clear All")
        clear_all_btn.clicked.connect(lambda: self.toggle_all(QtCore.Qt.Unchecked))

        btn_layout.addWidget(select_all_btn)
        btn_layout.addWidget(clear_all_btn)
        layout.addLayout(btn_layout)

        # 4. Action Buttons
        self.button_box = QtWidgets.QDialogButtonBox(
            QtWidgets.QDialogButtonBox.Ok | QtWidgets.QDialogButtonBox.Cancel,
            self
        )
        self.ok_btn = self.button_box.button(QtWidgets.QDialogButtonBox.Ok)
        self.ok_btn.setText("Create Nodes")
        self.button_box.accepted.connect(self.accept)
        self.button_box.rejected.connect(self.reject)
        layout.addWidget(self.button_box)

    def filter_items(self, text):
        query = text.strip().lower()
        for i in range(self.list_widget.count()):
            item = self.list_widget.item(i)
            item.setHidden(query not in item.text().lower())

    def toggle_all(self, state):
        for i in range(self.list_widget.count()):
            item = self.list_widget.item(i)
            if not item.isHidden():
                item.setCheckState(state)

    def get_selected_layers(self):
        selected = []
        for i in range(self.list_widget.count()):
            item = self.list_widget.item(i)
            if item.checkState() == QtCore.Qt.Checked:
                selected.append(item.text())
        return selected


# ---------------- NODE BUILDERS ----------------
def create_shuffle(layer):
    """Creates and configures a Shuffle node for Nuke 12-16+ or legacy versions."""
    if hasattr(nuke.nodes, 'Shuffle2'):
        node = nuke.nodes.Shuffle2()
        if 'in1' in node.knobs():
            node['in1'].setValue(layer)
        elif 'in' in node.knobs():
            node['in'].setValue(layer)
    else:
        node = nuke.nodes.Shuffle()
        node['in'].setValue(layer)

    node['label'].setValue(f"<b>{layer}</b>")
    return node


def create_remove():
    """Creates a Remove node configured to keep only RGBA."""
    node = nuke.nodes.Remove()
    node['operation'].setValue('keep')
    node['channels'].setValue('rgba')
    return node


# ---------------- TREE GENERATOR ----------------
def build_pass_branches(read_node, layers):
    read_x = read_node.xpos()
    read_y = read_node.ypos()

    spacing_x = 180
    rail_y = read_y + 150
    shuffle_y = rail_y + 80
    remove_y = shuffle_y + 60

    undo = nuke.Undo()
    undo.begin("EXR Split")
    try:
        # Central trunk Dot directly below the Read node
        trunk_dot = nuke.nodes.Dot()
        trunk_dot.setInput(0, read_node)
        trunk_dot.setXYpos(read_x + 34, rail_y)

        previous_dot = trunk_dot

        for i, layer in enumerate(layers):
            # Step out horizontally to the left
            col_x = read_x - ((i + 1) * spacing_x)
            safe_name = re.sub(r'[^a-zA-Z0-9_]', '_', layer)

            # 1. Rail Dot (aligns horizontally to the left)
            dot = nuke.nodes.Dot()
            dot.setInput(0, previous_dot)
            dot.setXYpos(col_x + 34, rail_y)
            previous_dot = dot

            # 2. Shuffle Node
            shuffle = create_shuffle(layer)
            shuffle.setName(f"Shuffle_{safe_name}", uncollide=True)
            shuffle.setInput(0, dot)
            shuffle.setXYpos(col_x, shuffle_y)

            # 3. Remove Node (strip all other channels)
            remove = create_remove()
            remove.setName(f"Remove_{safe_name}", uncollide=True)
            remove.setInput(0, shuffle)
            remove.setXYpos(col_x, remove_y)

    except Exception:
        nuke.message(f"Error creating nodes:\n\n{traceback.format_exc()}")
    finally:
        undo.end()


# ---------------- MAIN ENTRY POINT ----------------
def run():
    selected = nuke.selectedNodes()
    if len(selected) != 1 or selected[0].Class() != "Read":
        nuke.message("Select exactly one Read node with EXR layers.")
        return
    read_node = selected[0]

    exclude = {'rgba', 'rgb', 'alpha'}
    available_layers = [l for l in nuke.layers(read_node) if l not in exclude]

    if not available_layers:
        nuke.message("No extra layers found on the selected node.")
        return

    dialog = PassSelectorDialog(available_layers)
    execute = getattr(dialog, "exec", None) or dialog.exec_
    if execute() == QtWidgets.QDialog.Accepted:
        selected_layers = dialog.get_selected_layers()
        if not selected_layers:
            return
        build_pass_branches(read_node, selected_layers)
