# Linux

[Software Wiki](../README.md) · [Windows](windows.md) · [macOS](macos.md)

## Scripts and workflows

| Tool | Linux guide |
| --- | --- |
| FFmpeg | [Run Bash scripts](../ffmpeg/ffmpeg_linux_scripts.md) · [Add a right-click menu in Ubuntu Files](../ffmpeg/ffmpeg_linux_scripts.md#optional-right-click-menu-in-ubuntu-files) |
| Houdini | [Fix the dock icon on X11](../houdini/linux_desktop_integration.md#fix-the-missing-houdini-dock-icon-x11) · [Launch with a console](../houdini/linux_desktop_integration.md#launch-houdini-with-a-console-window) · [Find the startup scripts folder](../houdini/startup_scripts/startup_scripts.md#installation) |
| Nuke | [Set up Nuke Tools](../nuke/nuke_tools.md#installation) |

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
