# DaVinci Resolve on Ubuntu

[DaVinci Resolve](../davinci_resolve.md) · [Install Resolve](#install-resolve) · [Fix the dock icon](#fix-the-dock-icon)

This guide covers Ubuntu 24.04 and 26.04 with GNOME. The example uses **DaVinci Resolve 21.2.2**. If Resolve already opens and the dock shows a grey gear, skip to [Fix the dock icon](#fix-the-dock-icon).

## Install Resolve

Download the Linux ZIP from [Blackmagic Design](https://www.blackmagicdesign.com/support/family/davinci-resolve-and-fusion). In **Files**, open **Downloads**, right-click the ZIP and choose **Extract Here**. For another release or the Studio edition, use the folder and `.run` filename from your download.

### Install the dependencies

Resolve may report **Missing or outdated system packages detected**. Ubuntu adds `t64` to several package names that the installer checks. Open Terminal with **Ctrl+Alt+T** and install the Ubuntu packages.

```bash
sudo apt update &&
sudo apt install libapr1t64 libaprutil1t64 libasound2t64 libglib2.0-0t64 \
  libxcb-composite0 libxcb-cursor0 libxcb-xinerama0 libxcb-xinput0
```

### Run the installer

Once APT finishes successfully, double-click the extracted `.run` file. If Resolve still lists the old package names, close the warning and run the following commands. `SKIP_PACKAGE_CHECK=1` skips all package checks for this run, so resolve any APT errors first.

```bash
cd ~/Downloads/DaVinci_Resolve_21.2.2_Linux &&
chmod u+x DaVinci_Resolve_21.2.2_Linux.run &&
sudo SKIP_PACKAGE_CHECK=1 ./DaVinci_Resolve_21.2.2_Linux.run
```

If the installer reports that `libfuse.so.2` is missing, run `sudo apt install libfuse2t64` and try again.

Complete the installer, press **Super** and open **DaVinci Resolve** from search. If it fails to open, run it as your normal user to see the error.

```bash
/opt/resolve/bin/resolve
```

## Fix the dock icon

If search shows the Resolve logo but the dock shows a grey gear labelled **resolve**, first close Resolve and reopen it from search. If the gear remains, GNOME may be unable to match the window to its launcher.

Close Resolve and unpin any old Resolve shortcut. Run the whole block in Terminal **without sudo**. It sets `StartupWMClass=resolve` for your account and keeps the launcher's existing icon and command. The fix backs up an existing local launcher before changing it. If Terminal cannot find `desktop-file-edit`, install `desktop-file-utils` with APT and rerun the block.

```bash
(
  set -e
  apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  command -v desktop-file-edit >/dev/null || { echo "Install desktop-file-utils first."; exit 1; }
  mkdir -p "$apps"
  for file in "$apps"/*.desktop /usr/local/share/applications/*.desktop \
              /usr/share/applications/*.desktop; do
    [ -f "$file" ] || continue
    grep -Eq '^Exec=(.*[[:space:]])?"?/opt/resolve/bin/resolve(["[:space:]]|$)' "$file" || continue
    dest="$apps/${file##*/}"
    if [ -L "$dest" ]; then
      echo "Check the launcher symlink manually: $dest"
      exit 1
    elif [ -f "$dest" ]; then
      [ "$file" = "$dest" ] || continue
      if grep -qx 'StartupWMClass=resolve' "$dest"; then
        echo "Already configured: $dest"
        exit 0
      fi
      [ -e "$dest.bak" ] || cp "$dest" "$dest.bak"
    else
      cp "$file" "$dest"
    fi
    desktop-file-edit --set-key=StartupWMClass --set-value=resolve "$dest"
    update-desktop-database "$apps"
    echo "Updated $dest"
    exit 0
  done
  echo "No launcher found for /opt/resolve/bin/resolve."
  exit 1
)
```

Press **Super** and launch **DaVinci Resolve** again. Check that the running window uses the same logo as the search result. Right-click the dock icon and select **Pin to Dash**.

### If the gear remains

Run the following command and click inside the main Resolve window.

```bash
xprop WM_CLASS
```

The usual result is `"resolve", "resolve"`. If `xprop` cannot select the window, press **Alt+F2**, type `lg`, press **Enter** and open **Windows**. Find Resolve's window class and press **Esc**.

If the class differs, open the file printed by the fix in a text editor and set `StartupWMClass=` to that exact value, including capitalisation. Save and reopen Resolve. If the dock still shows the old icon, save your work, log out and log back in.

### Undo the change

Close Resolve. In **Files**, press **Ctrl+L** and open the folder containing the launcher printed by the fix. If there is a matching `.desktop.bak` file, restore it by removing the `.bak` suffix and replacing the edited launcher. If the fix created a new launcher, move only that local copy to the Trash. Reopen Resolve from search.

See [AppImage's FUSE troubleshooting guide](https://docs.appimage.org/user-guide/troubleshooting/fuse.html) and [GNOME's explanation of window matching](https://discourse.gnome.org/t/double-icons-for-pinned-programs-on-taskbar/20480).
