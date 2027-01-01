# Linux

[Create an app shortcut with a custom icon](#create-an-app-shortcut-with-a-custom-icon) · [Disable Wacom touch permanently (X11)](#disable-wacom-touch-permanently-x11)

For Bash scripts that create project folders, see [Project Folder Templates](project_templates/project_folder_templates.md#linux).

For DaVinci Resolve, see [Ubuntu installation and dock icon](../davinci_resolve/linux/linux_desktop_integration.md).

For Nuke, NukeX and Nuke Studio, see [Ubuntu shortcuts and dock icons](../nuke/linux/linux_desktop_integration.md).

## Create an app shortcut with a custom icon

Use this for a downloaded Linux executable or AppImage that has no entry in the applications menu. The shortcut appears in search for your account and can be pinned to the dock.

### Prepare the app and icon

1. Extract the archive if needed. Move the app to a permanent folder such as `~/Apps/My App/`. Keep any files it came with together.
2. Look for a PNG or SVG logo in the app folder. If you need one, download the image from the project's website or repository and save it beside the executable. A square PNG such as 256 × 256 works well.
3. In **Files**, open the folder containing the executable. Right-click an empty area and choose **Open in Terminal**. Run `ls` to check the filenames.

### Create the launcher

Edit the first four lines, then paste the whole block into that terminal. Use a unique lowercase ID with no spaces. Running the block again with the same ID replaces that shortcut.

```bash
name="My App"             # Name shown in search
id="my-app"               # Creates my-app.desktop
app="My App.AppImage"     # Executable filename, including any extension
icon="logo.png"           # Image filename or relative path, e.g. icons/logo.svg

launchers="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
chmod u+x -- "$app" &&
mkdir -p "$launchers" &&
cat > "$launchers/$id.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$name
Exec="$PWD/$app"
Path=$PWD
Icon=$PWD/$icon
Terminal=false
EOF
```

The shell fills in the full paths using the current folder (`$PWD`). Keep the quotes around the executable in `Exec` so paths with spaces work. Leave `Icon` unquoted.

### Pin or update the shortcut

On Ubuntu with GNOME, press **Super**, search for the app by name and open it to check it works. Right-click the search result and choose **Pin to Dash** or **Add to Favourites**, depending on your version.

- **Change the icon.** Save the new image under a fresh filename, update `icon` and run the block again with the same ID. If the dock still shows the old icon, unpin and pin it again.
- **Moved or updated the app?** Open a terminal in the new folder, update the filenames and rerun the block with the same ID.
- **No icon or the app won't open?** Run `ls -l -- "$app" "$icon"` in the same terminal to check both paths and capitalisation. Run `"./$app"` to see any startup errors.

## Disable Wacom touch permanently (X11)

This is primarily for older Wacom pen-and-touch tablets that lack a dedicated physical button or switch to disable touch input. The Xorg configuration turns off finger touch while leaving pen input, pressure sensitivity and tablet buttons available. Unlike a login script, it is applied when the driver initializes the tablet, including after USB reconnections.

### Check the session and driver

On Ubuntu, confirm that the session is X11 and that the Wacom touch device is listed by `xsetwacom`. This configuration is not for Wayland.

```bash
echo $XDG_SESSION_TYPE
xsetwacom list devices
```

The session should be `x11` and the touch device should be marked `type: TOUCH`.

### Configure Xorg

Create a local configuration file:

```bash
sudo mkdir -p /etc/X11/xorg.conf.d
sudo nano /etc/X11/xorg.conf.d/99-wacom-no-touch.conf
```

Add:

```text
Section "InputClass"
    Identifier "Disable Wacom Touch"
    MatchDriver "wacom"
    Option "Touch" "off"
EndSection
```

Save the file, save any open work and reboot:

```bash
sudo reboot
```

The rule applies to devices using the Xorg Wacom driver, rather than just one USB connection or device ID.

### Verify after reconnecting

List the devices and replace the example name with the exact name of your `TOUCH` device:

```bash
xsetwacom list devices
xsetwacom get "YOUR TOUCH DEVICE NAME" Touch
```

The result should be `off`. Unplug and reconnect the tablet, run the check again, and confirm that the pen, pressure sensitivity and buttons still work. Once verified, remove any older Wacom touch login script from Startup Applications.

### Troubleshooting

If GNOME overrides the touch setting, or the touch device is handled by a different driver, Xorg can instead ignore a separate finger-only input device. First check the kernel device names:

```bash
grep -Hi wacom /sys/class/input/event*/device/name
```

Only use this alternative if the finger input has its own separate device name. Replace the previous `InputClass` section with the following and substitute the actual finger device name for the example:

```text
Section "InputClass"
    Identifier "Ignore Wacom Finger Input"
    MatchProduct "Wacom Intuos Pro M Finger"
    Option "Ignore" "on"
EndSection
```

Reboot and test again. Do not match the entire tablet or a device shared with the pen, as this could also disable pen input.

### Restore touch

Remove the configuration file and reboot:

```bash
sudo rm /etc/X11/xorg.conf.d/99-wacom-no-touch.conf
sudo reboot
```

Remove any older touch-disabling startup command as well.

References: [Wacom Xorg driver options](https://manpages.ubuntu.com/manpages/focal/man4/wacom.4.html) and [Xorg InputClass configuration](https://manpages.ubuntu.com/manpages/jammy/man5/xorg.conf.5.html).
