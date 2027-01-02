# Linux Desktop Integration

[Dock icon (X11)](#fix-the-missing-houdini-dock-icon-x11) · [Console window](#launch-houdini-with-a-console-window) · [Scene file associations and icons](#scene-file-associations-and-icons) · [Updating Houdini](#updating-houdini) · [Missing file icon](#if-the-file-icon-is-missing)

> The manual dock fix was tested on Ubuntu 24.04.5 LTS (GNOME, X11) with Houdini FX 22.0.508.

## Fix the missing Houdini dock icon (X11)

If Ubuntu search shows the Houdini icon but the dock shows a generic gear, GNOME may be unable to match the running window to its shortcut.

1. [Download associate-houdini.sh](https://github.com/gimmemoreice/software-wiki/raw/refs/heads/main/houdini/linux/associate-houdini.sh) and close Houdini.
2. In Files, right-click the script, enable **Properties → Executable as Program**, then right-click it again and choose **Run as a Program**.
3. Open Houdini from Ubuntu’s application menu and check the dock. If a pinned shortcut still points to an older build, unpin it and pin the new one.

The script sets `StartupWMClass=Houdini FX` on a user-level copy of the selected build’s launcher. It keeps the launch command and terminal settings intact. If it can’t find a matching launcher, it adds a **Houdini FX** menu entry using the scene opener. The script also [sets the default application for Houdini scenes](#scene-file-associations-and-icons).

When you switch builds, the script undoes its changes to the previous launcher unless you’ve edited it since setup. Backups of customised launchers are stored in `~/.local/share/local-houdini-scene/` as `launcher-*.bak`.

### If the dock still shows a gear

With Houdini open, run the following command.

```bash
xprop WM_CLASS
```

Click the Houdini window. For Houdini FX, expect the following output.

```text
WM_CLASS(STRING) = "Houdini FX", "Houdini FX"
```

If the window class differs, substitute the second quoted value in the following command and run it again after each build update.

```bash
HOUDINI_WM_CLASS="Houdini FX" bash ~/Downloads/associate-houdini.sh
```

### Manual dock fix

To fix just the dock while keeping your existing scene associations, locate the installed desktop shortcut.

```bash
find /usr/share/applications -iname '*houdini*.desktop'
```

Create a user-level copy, replacing the build number with your installed version.

```bash
mkdir -p ~/.local/share/applications

cp -n /usr/share/applications/com.sidefx.houdini22.0.508.desktop \
   ~/.local/share/applications/
```

Edit the shortcut.

```bash
nano ~/.local/share/applications/com.sidefx.houdini22.0.508.desktop
```

Add or update the following entry under `[Desktop Entry]`.

```ini
StartupWMClass=Houdini FX
```

Save and restart Houdini. This associates the running window with its desktop shortcut, provided the shortcut has a valid icon.

## Launch Houdini with a console window

**Double-clicking a scene** opens a Houdini Console window automatically with the updated [scene file associations](#scene-file-associations-and-icons). If GNOME Terminal is missing or fails to open, the scene opens directly in Houdini without a console.

**Launching from the dock or application menu** uses a separate shortcut. To see Python startup messages, warnings and errors there too, edit the shortcut as shown below.

```ini
Exec="/opt/hfs22.0.508/bin/houdini" -foreground
Terminal=true
StartupWMClass=Houdini FX
```

Replace the installation path with the one matching your Houdini build.

If the terminal does not appear, explicitly launch GNOME Terminal:

```ini
Exec=gnome-terminal --title "Houdini Console" -- /opt/hfs22.0.508/bin/houdini -foreground
Terminal=false
StartupWMClass=Houdini FX
```

Launch Houdini from the Ubuntu application menu or dock rather than SideFX Launcher.

Minimize the console instead of closing it, as closing it may terminate Houdini.

These changes are specific to the installed build and may need to be reapplied after installing a new version.

## Scene file associations and icons

[Download associate-houdini.sh](https://github.com/gimmemoreice/software-wiki/raw/refs/heads/main/houdini/linux/associate-houdini.sh) to open `.hip`, `.hiplc` and `.hipnc` scenes in Houdini by double-clicking them. The [script](associate-houdini.sh) selects the newest detected Houdini build, looks for its icon and applies the [dock fix](#fix-the-missing-houdini-dock-icon-x11). If you used an older copy of the script, download the updated script and run it again to replace the installed scene opener.

1. In Ubuntu Files, right-click the downloaded script, open **Properties** and enable **Executable as Program**. You only need to do this once per download.
2. Right-click the script and select **Run as a Program**. Setup shows the installation folder it selected. If it can’t find a build, choose the folder containing `bin/houdini`, for example `/opt/hfs22.0.508`.

When setup finishes, reopen Files and double-click a scene to check that Houdini loads the scene and GNOME Terminal displays the console. Keep the console open while you work.

### Updating Houdini

After installing a new build, **run the same script again**. You can use **Run as a Program** in Files or run the following command in a terminal without `sudo`.

```bash
bash ~/Downloads/associate-houdini.sh
```

Setup checks `~/Applications`, `/opt`, `/usr/local`, `~/opt`, `~/.local/opt`, your home folder and the installation named by `$HFS` if set. It also checks common SideFX and Houdini subfolders. Each build needs an executable `bin/houdini` and a readable `houdini_setup.bash` or `houdini_setup`.

Setup compares version numbers in folder names, so `hfs22.0.100` ranks above `hfs22.0.99`. Unversioned folders come last. All three scene types keep opening in the selected build until you run setup again. Setup also applies the dock fix to the selected build. Manual console settings apply to the dock or application shortcut only.

**List detected builds** in priority order without changing any settings.

```bash
bash ~/Downloads/associate-houdini.sh --list
```

**Choose a different build** from the list when several are installed.

```bash
bash ~/Downloads/associate-houdini.sh --choose
```

**Use a specific installation** by passing its folder directly. This also works for a build outside the usual locations.

```bash
bash ~/Downloads/associate-houdini.sh /opt/hfs22.0.508
```

### If the file icon is missing

If the script can’t find the Houdini icon, choose a PNG or SVG when prompted. You can also click **Cancel** to skip the icon and still set up double-clicking. If Files keeps showing the old icon, sign out and back in to refresh it.
