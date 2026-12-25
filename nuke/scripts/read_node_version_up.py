
from nuke_sequence_utils import find_latest
import os
import re
import nuke

try:
    from PySide2 import QtCore, QtGui, QtWidgets
except ImportError:
    from PySide6 import QtCore, QtGui, QtWidgets

# Extensions considered valid image/movie sources when the format changes between versions
KNOWN_EXTS = {
    ".exr", ".png", ".dpx", ".jpg", ".jpeg", ".tif", ".tiff",
    ".tga", ".mov", ".mp4", ".mxf", ".psd", ".hdr",
}


def get_ext(path):
    return os.path.splitext(path)[1].lower()


def format_change_text(old_path, new_path):
    """Returns '.exr → .png' if extension differs, otherwise an em dash."""
    old_ext, new_ext = get_ext(old_path), get_ext(new_path)
    if old_ext != new_ext:
        return f"{old_ext} \u2192 {new_ext}"
    return "\u2014"


class VersionUpdateConfirmDialog(QtWidgets.QDialog):
    """PySide dialog showing a table of Read nodes with available version updates."""

    def __init__(self, updates_data, parent=None):
        super(VersionUpdateConfirmDialog, self).__init__(parent)
        self.setWindowTitle("Read Node Updates Found")
        self.resize(900, 360)

        self.updates_data = updates_data

        layout = QtWidgets.QVBoxLayout(self)

        label = QtWidgets.QLabel(
            f"Found <b>{len(updates_data)}</b> Read node(s) with newer versions on disk:"
        )
        layout.addWidget(label)

        self.table = QtWidgets.QTableWidget(len(updates_data), 4)
        self.table.setHorizontalHeaderLabels(
            ["File Name", "Current Version", "Latest Version Found", "Format"]
        )

        header = self.table.horizontalHeader()
        header.setSectionResizeMode(0, QtWidgets.QHeaderView.Stretch)
        header.setSectionResizeMode(1, QtWidgets.QHeaderView.ResizeToContents)
        header.setSectionResizeMode(2, QtWidgets.QHeaderView.ResizeToContents)
        header.setSectionResizeMode(3, QtWidgets.QHeaderView.ResizeToContents)

        self.table.setSelectionBehavior(QtWidgets.QAbstractItemView.SelectRows)
        self.table.setSelectionMode(
            QtWidgets.QAbstractItemView.ExtendedSelection
        )

        warn_color = QtGui.QColor(255, 160, 40)

        for i, item in enumerate(updates_data):
            old_path, new_path = item[3], item[4]
            filename_only = os.path.basename(old_path)

            file_item = QtWidgets.QTableWidgetItem(filename_only)
            curr_item = QtWidgets.QTableWidgetItem(item[1])
            new_item = QtWidgets.QTableWidgetItem(item[2])

            fmt_text = format_change_text(old_path, new_path)
            fmt_item = QtWidgets.QTableWidgetItem(fmt_text)
            if get_ext(old_path) != get_ext(new_path):
                fmt_item.setForeground(warn_color)
                font = fmt_item.font()
                font.setBold(True)
                fmt_item.setFont(font)
                fmt_item.setToolTip(
                    f"Format changes between versions.\nOld: {old_path}\nNew: {new_path}\n"
                    "Check colorspace / premult after updating."
                )

            self.table.setItem(i, 0, file_item)
            self.table.setItem(i, 1, curr_item)
            self.table.setItem(i, 2, new_item)
            self.table.setItem(i, 3, fmt_item)

        self.table.selectAll()
        layout.addWidget(self.table)

        buttons = QtWidgets.QDialogButtonBox(
            QtWidgets.QDialogButtonBox.Ok | QtWidgets.QDialogButtonBox.Cancel,
            self,
        )
        self.ok_btn = buttons.button(QtWidgets.QDialogButtonBox.Ok)
        self.ok_btn.setText("Update Selected")

        buttons.accepted.connect(self.on_accept)
        buttons.rejected.connect(self.reject)
        layout.addWidget(buttons)

    def on_accept(self):
        """Ensure at least one row is selected before accepting."""
        selected_rows = set(
            index.row() for index in self.table.selectedIndexes()
        )
        if not selected_rows:
            QtWidgets.QMessageBox.warning(
                self,
                "No Selection",
                "Please select at least one row in the table to update.",
            )
            return
        self.accept()

    def get_selected_updates(self):
        """Returns only the update entries corresponding to selected rows."""
        selected_rows = sorted(
            list(set(index.row() for index in self.table.selectedIndexes()))
        )
        return [self.updates_data[row] for row in selected_rows]


def run_auto_version_check():
    read_nodes = nuke.allNodes("Read")
    if not read_nodes:
        QtWidgets.QMessageBox.information(
            None, "No Read Nodes", "No Read nodes found in the current script."
        )
        return

    print("=== STARTING READ NODE VERSION CHECK ===")
    updates_found = []
    errors = []

    for node in read_nodes:
        # Raw knob value keeps the padding token (####, %04d) instead of a resolved frame number
        filepath = node["file"].value()

        if not filepath:
            print(f"[{node.name()}] Skipped: File path is empty.")
            continue

        if any(char in filepath for char in "[]$") or node["file"].hasExpression():
            errors.append(f"{node.name()}: dynamic path skipped")
            continue
        try:
            result, status = find_latest(filepath, KNOWN_EXTS)
        except OSError as exc:
            errors.append(f"{node.name()}: {exc}")
            continue

        if result:
            curr_tag, latest_tag, latest_path = result
            updates_found.append(
                (node, curr_tag, latest_tag, filepath, latest_path)
            )
            fmt = format_change_text(filepath, latest_path)
            fmt_note = f"  [FORMAT CHANGE {fmt}]" if fmt != "\u2014" else ""
            print(
                f"[UPDATE FOUND] {node.name()}: {curr_tag} -> {latest_tag}{fmt_note}\n  Target: {latest_path}"
            )
        else:
            print(f"[{node.name()}] {status}")

    print("========================================")

    if errors:
        nuke.message("Skipped reads:\n" + "\n".join(errors))
    if not updates_found and errors:
        return
    if not updates_found:
        QtWidgets.QMessageBox.information(
            None,
            "Up to Date",
            "No newer versions were found for any Read nodes on the server.",
        )
        return

    dialog = VersionUpdateConfirmDialog(updates_found)
    execute = getattr(dialog, "exec", None) or dialog.exec_
    if execute() == QtWidgets.QDialog.Accepted:
        selected_updates = dialog.get_selected_updates()
        updated_count = 0
        format_changed = []
        undo = nuke.Undo()
        undo.begin("Version Up Reads")
        try:
            for node, curr_tag, latest_tag, curr_path, latest_path in (
                selected_updates
            ):
                node["file"].setValue(latest_path)
                updated_count += 1
                if get_ext(curr_path) != get_ext(latest_path):
                    format_changed.append(node.name())
                print(f"[UPDATED] {node.name()} to {latest_tag}")

        finally:
            undo.end()

        msg = f"Successfully updated {updated_count} selected Read node(s) to the latest version."
        if format_changed:
            msg += (
                f"\n\n{len(format_changed)} node(s) changed file format. "
                "Check colorspace / premult / frame range on:\n  "
                + "\n  ".join(format_changed)
            )
        QtWidgets.QMessageBox.information(None, "Update Complete", msg)
    else:
        print("Version update cancelled by user.")


# Execute check
run = run_auto_version_check
