# Nuke shortcuts on Ubuntu

[Nuke](../nuke.md) · [Create the shortcuts](#create-the-shortcuts) · [Script files and icons](#script-files-and-icons) · [Check the dock icon](#check-the-dock-icon)

Use [nuke-shortcuts.py](nuke-shortcuts.py) to add separate menu entries for **Nuke**, **NukeX** and **Nuke Studio**. The same script sets up double-clicking and file icons for `.nk`, `.nknc` and `.nkind` in Ubuntu Files. If you already installed the shortcuts, download the latest script and run it again.

## Create the shortcuts

The script expects `~/Applications/Nuke17.1v3/Nuke17.1`. For a different build or installation folder, edit `VERSION` or `ROOT` near the top of the script first.

1. Close all Nuke windows and [download nuke-shortcuts.py](https://github.com/gimmemoreice/software-wiki/raw/refs/heads/main/nuke/linux/nuke-shortcuts.py).
2. In Ubuntu Files, right-click the script, open **Properties** and enable **Executable as Program**.
3. Right-click the script and select **Run as a Program**.
4. Press **Super**, search for **Nuke** and open the edition you want. Right-click its dock icon to pin it.

If no message appears, run the downloaded script in a terminal to see the result. Use your normal account without `sudo`.

```bash
python3 ~/Downloads/nuke-shortcuts.py
```

The script looks for each product's icon in the Nuke installation. It writes the launchers to `~/.local/share/applications/` by default and backs up any launcher it replaces under `~/.local/share/nuke-shortcut-backups/`. It leaves the Nuke installation and your scripts unchanged.

## Script files and icons

Reopen Files and double-click a trusted script. Existing and new scripts use the standard Nuke icon, including files with uppercase extensions.

| Extension | Opens in | Launch flag |
| --- | --- | --- |
| `.nk` | Nuke | None |
| `.nknc` | Nuke Non-commercial | `--nc` |
| `.nkind` | Nuke Indie | `--indie` |

Each edition needs its own valid licence or activation. The Non-commercial and Indie handlers stay out of application search. The installer sets these defaults for your account each time it runs.

**If a file still shows a generic icon**, press **Ctrl+R** in Files. If the installer couldn't find the Nuke icon, locate a PNG or SVG under `plugins/icons/`, set `FILE_ICON` near the top of the script and run it again. For example, if this file exists, use the following line.

```python
FILE_ICON = ROOT / "plugins/icons/NukeApp48.png"
```

**If the wrong application opens**, check a real script with the following command, replacing the example path. For a `.nknc` file, look for `application/x-nuke-noncommercial` and `foundry-nuke-script`. The second command should list `NukeNC17.1v3.desktop` as the default for this build.

```bash
gio info -a standard::content-type,standard::icon "shot 01.nknc"
gio mime application/x-nuke-noncommercial
```

To restore a previous application, right-click a file of that type in Files, select **Open With**, choose the application and enable **Always use for this file type**. Repeat for each extension you want to change.

## Check the dock icon

**Wrong icon in search.** Check the icon paths in the script's output. If it reports a fallback, look in `~/Applications/Nuke17.1v3/plugins/icons/` and set `Icon=` in the corresponding `.desktop` file to the full path of the correct image.

**Correct icon in search but a gear in the dock.** GNOME may have trouble matching the running window to its launcher. Close the app and reopen it from the new search result. Launching the executable directly skips the window name set by the shortcut.

| Menu entry | Launch flag | Expected window instance |
| --- | --- | --- |
| Nuke | None | `Nuke17.1v3` |
| NukeX | `--nukex` | `NukeX17.1v3` |
| Nuke Studio | `--studio` | `NukeStudio17.1v3` |

The shortcuts use Qt's X11 backend (`xcb`, via XWayland on Wayland) and set `RESOURCE_NAME` to match `StartupWMClass`. To check whether the running app honours this setting, run the following command and click inside its main window.

```bash
xprop WM_CLASS
```

Compare the first quoted value with the table. If each edition reports a distinct name, use that exact value for `StartupWMClass=` in its launcher and reopen the app. If all three report the same instance and class, GNOME may group them under one dock icon even with separate menu entries.

## Remove the shortcuts

In Files, press **Ctrl+L** and enter `~/.local/share/applications/`. Move the three launchers listed above and the two file handlers (`NukeNC17.1v3.desktop` and `NukeIndie17.1v3.desktop`) to the Trash. To restore a previous shortcut, copy it back from the backup folder printed during setup.

To remove the file types and icon too, move `~/.local/share/mime/packages/local-nuke-scripts.xml` and the `foundry-nuke-script` icon under `~/.local/share/icons/hicolor/<size>/mimetypes/` to the Trash. Refresh the databases and reopen Files.

```bash
update-mime-database ~/.local/share/mime
update-desktop-database ~/.local/share/applications
gtk-update-icon-cache -qft ~/.local/share/icons/hicolor
```

See Foundry's [file association guide](https://support.foundry.com/hc/en-us/articles/360012996299), [Linux shortcuts guide](https://support.foundry.com/hc/en-us/articles/360010199779) and [Nuke launch options](https://learn.foundry.com/nuke/content/getting_started/installation/launching_nuke_linux.html).
