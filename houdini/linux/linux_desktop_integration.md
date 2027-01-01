# Linux Desktop Integration

[Dock icon (X11)](#fix-the-missing-houdini-dock-icon-x11) · [Console window](#launch-houdini-with-a-console-window) · [Scene file associations and icons](#scene-file-associations-and-icons) · [Missing file icon](#if-the-file-icon-is-missing)

> Tested on Ubuntu 24.04.5 LTS (GNOME, X11) with Houdini 22.0.508.

## Fix the missing Houdini dock icon (X11)

If Houdini displays a generic gear icon in Ubuntu's dock, the running window may not be correctly associated with its desktop shortcut.

With Houdini open, run:

```bash
xprop WM_CLASS
```

Click the Houdini window. The expected output is:

```text
WM_CLASS(STRING) = "Houdini FX", "Houdini FX"
```

Locate the installed desktop shortcut:

```bash
find /usr/share/applications -iname '*houdini*.desktop'
```

Create a user-level copy, replacing the build number with your installed version:

```bash
mkdir -p ~/.local/share/applications

cp -n /usr/share/applications/com.sidefx.houdini22.0.508.desktop \
   ~/.local/share/applications/
```

Edit the shortcut:

```bash
nano ~/.local/share/applications/com.sidefx.houdini22.0.508.desktop
```

Add or update the following entry under `[Desktop Entry]`:

```ini
StartupWMClass=Houdini FX
```

Save and restart Houdini. This associates the running window with its desktop shortcut, provided the shortcut has a valid icon.

## Launch Houdini with a console window

On Linux, Houdini runs in the background by default. To display Python startup messages, warnings and errors in a terminal, modify the same desktop shortcut:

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

Double-click a `.hip`, `.hiplc` or `.hipnc` file in Ubuntu Files to open it in Houdini. The [setup script](associate-houdini.sh) registers all three extensions for your user account and looks for the Houdini icon in the desktop shortcut and installation folder. It leaves your scenes and existing application shortcut unchanged.

1. [Download associate-houdini.sh](https://github.com/gimmemoreice/software-wiki/raw/refs/heads/main/houdini/linux/associate-houdini.sh) and save it in **Downloads**.
2. Open Terminal and run the script without `sudo`.

   ```bash
   bash "$HOME/Downloads/associate-houdini.sh"
   ```

3. If you have several Houdini builds, enter the number of the one you want. If the script cannot find Houdini, paste the installation folder, for example `/opt/hfs22.0.508`.
4. Reopen Files and double-click a scene. Check that Houdini loads the selected file and that Files shows the Houdini icon.

Run the script again to switch builds or if you remove the selected build after an upgrade.

### If the file icon is missing

If the script printed `Using Houdini icon from` but Files still shows a generic icon, finish any file transfers, quit Files with `nautilus -q` and reopen it.

If the script could not find the icon, the file associations still work. Run it again with the Houdini installation folder and a PNG or SVG icon as arguments. Replace both paths with your own.

```bash
bash "$HOME/Downloads/associate-houdini.sh" /opt/hfs22.0.508 "$HOME/Pictures/houdini.png"
```
