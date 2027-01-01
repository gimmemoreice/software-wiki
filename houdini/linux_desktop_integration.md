# Linux Desktop Integration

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
