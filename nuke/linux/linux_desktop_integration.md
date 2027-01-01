# Nuke shortcuts on Ubuntu

[Nuke](../nuke.md) · [Create the shortcuts](#create-the-shortcuts) · [Updating Nuke](#updating-nuke) · [Script files and icons](#script-files-and-icons) · [Check the dock icon](#check-the-dock-icon)

Use [nuke-shortcuts.py](nuke-shortcuts.py) to add separate menu entries for **Nuke**, **NukeX** and **Nuke Studio**. The same script sets up double-clicking and file icons for `.nk`, `.nknc` and `.nkind` in Ubuntu Files. If you already installed the shortcuts, download the latest script and run it again.

## Create the shortcuts

The installer selects the newest Nuke build it finds and shows its version and folder when it finishes.

1. Close all Nuke windows and [download nuke-shortcuts.py](https://github.com/gimmemoreice/software-wiki/raw/refs/heads/main/nuke/linux/nuke-shortcuts.py).
2. In Ubuntu Files, right-click the script, open **Properties** and enable **Executable as Program**.
3. Right-click the script and select **Run as a Program**.
4. Press **Super**, search for **Nuke** and open the edition you want. Right-click its dock icon to pin it.

If no message appears, run the downloaded script in a terminal to see the result. Use your normal account without `sudo`.

```bash
python3 ~/Downloads/nuke-shortcuts.py
```

The script looks for each product's icon in the Nuke installation. It writes the launchers to `~/.local/share/applications/` by default and backs up any launcher it replaces under `~/.local/share/nuke-shortcut-backups/`. It leaves the Nuke installation and your scripts unchanged.

## Updating Nuke

After installing a new build, close Nuke and run the same script again. **No edits or new download are needed.** Detection runs during setup. The shortcuts keep using the selected build until you run setup again.

The script checks `~/Applications`, `/usr/local`, `/opt`, `~/.local/opt` and your home folder, including their `Foundry`, `TheFoundry` and `Nuke` subfolders. It checks for a matching executable, such as `Nuke17.1` inside `Nuke17.1v3`. It compares versions numerically, so `17.1v10` wins over `17.1v9`. For the same build in multiple locations, `~/Applications` takes priority.

List the builds detected on this machine, newest first, without changing anything.

```bash
python3 ~/Downloads/nuke-shortcuts.py --list
```

To choose an older build or one outside the search locations, pass its installation folder. Use the folder name supplied by Foundry.

```bash
python3 ~/Downloads/nuke-shortcuts.py "$HOME/Applications/Nuke17.1v3"
```

The installer updates the three menu shortcuts and all three file associations together. It reuses recognised launcher filenames to keep dock pins working. A filename may still contain the original build number. Check the application menu or the launcher's `Exec=` line for the active build.

## Script files and icons

Reopen Files and double-click a trusted script. Existing and new scripts use the standard Nuke icon, including files with uppercase extensions.

| Extension | Opens in | Launch flag |
| --- | --- | --- |
| `.nk` | Nuke | None |
| `.nknc` | Nuke Non-commercial | `--nc` |
| `.nkind` | Nuke Indie | `--indie` |

Each edition needs its own valid licence or activation. The Non-commercial and Indie handlers stay out of application search. The installer sets these defaults for your account each time it runs.

**If a file still shows a generic icon**, press **Ctrl+R** in Files. If the installer couldn’t find the Nuke icon, rerun it with the path to an existing PNG or SVG. Adjust this example to match the icon on disk.

```bash
python3 ~/Downloads/nuke-shortcuts.py --icon "$HOME/Applications/Nuke17.1v3/plugins/icons/NukeApp48.png"
```

**If the wrong application opens**, check a real script with the following command, replacing the example path. For a `.nknc` file, look for `application/x-nuke-noncommercial` and `foundry-nuke-script`. The second command should list `NukeNC-current.desktop` or a reused launcher such as `NukeNC17.1v3.desktop`.

```bash
gio info -a standard::content-type,standard::icon "shot 01.nknc"
gio mime application/x-nuke-noncommercial
```

To restore a previous application, right-click a file of that type in Files, select **Open With**, choose the application and enable **Always use for this file type**. Repeat for each extension you want to change.

## Check the dock icon

**Wrong icon in search.** Check the icon paths in the script's output. If it reports a fallback, look in `~/Applications/Nuke17.1v3/plugins/icons/` and set `Icon=` in the corresponding `.desktop` file to the full path of the correct image.

**Correct icon in search but a gear in the dock.** GNOME may have trouble matching the running window to its launcher. Close the app and reopen it from the new search result. Launching the executable directly skips the window name set by the shortcut.

These examples use Nuke 17.1v3. Substitute the selected build number when checking another version.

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

In Files, press **Ctrl+L** and enter `~/.local/share/applications/`. Fresh installs create `Nuke-current.desktop`, `NukeX-current.desktop`, `NukeStudio-current.desktop`, `NukeNC-current.desktop` and `NukeIndie-current.desktop`. Upgrades can keep older filenames. To identify the files to move to the Trash, run the following command.

```bash
grep -lFx "X-NukeShortcuts-Managed=true" ~/.local/share/applications/Nuke*.desktop
```

Move only the listed launchers to the Trash. To restore a previous shortcut, copy it back from the backup folder printed during setup.

To remove the file types and icon too, move `~/.local/share/mime/packages/local-nuke-scripts.xml` and the `foundry-nuke-script` icon under `~/.local/share/icons/hicolor/<size>/mimetypes/` to the Trash. Refresh the databases and reopen Files.

```bash
update-mime-database ~/.local/share/mime
update-desktop-database ~/.local/share/applications
gtk-update-icon-cache -qft ~/.local/share/icons/hicolor
```

See Foundry's [file association guide](https://support.foundry.com/hc/en-us/articles/360012996299), [Linux shortcuts guide](https://support.foundry.com/hc/en-us/articles/360010199779) and [Nuke launch options](https://learn.foundry.com/nuke/content/getting_started/installation/launching_nuke_linux.html).
