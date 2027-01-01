# Nuke shortcuts on Ubuntu

[Nuke](../nuke.md) · [Create the shortcuts](#create-the-shortcuts) · [Check the dock icon](#check-the-dock-icon)

If Nuke launches from the terminal but Ubuntu's application search finds nothing, use [nuke-shortcuts.py](nuke-shortcuts.py) to add separate menu entries for **Nuke**, **NukeX** and **Nuke Studio**. All three use the same executable.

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

The script looks for each product's icon in the Nuke installation. It writes the launchers to `~/.local/share/applications/` by default and backs up any launcher it replaces under `~/.local/share/nuke-shortcut-backups/`. It leaves the Nuke installation and file associations alone.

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

In Files, press **Ctrl+L** and enter `~/.local/share/applications/`. Move only the three launcher files named after the window instances above (with the `.desktop` extension) to the Trash. To restore a previous shortcut, copy it back from the backup folder printed during setup.

See Foundry's [Linux shortcuts guide](https://support.foundry.com/hc/en-us/articles/360010199779) and [Nuke launch options](https://learn.foundry.com/nuke/content/getting_started/installation/launching_nuke_linux.html).
