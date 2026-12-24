# macOS

[Networking and SSH](#networking-and-ssh) · [Files and folders](#files-and-folders) · [Disks](#disks) · [Finder and preferences](#finder-and-preferences) · [System utilities](#system-utilities)

## Networking and SSH

### Inspect network information

Use these commands to check your Mac’s IPv4 address or see which nearby devices it has cached.

**Find your local IP address** — Replace `en0` with your active network interface if needed.

```bash
ipconfig getifaddr en0
```

**View the ARP cache** — List cached IPv4 addresses and their hardware addresses. Devices missing from the cache won’t appear.

```bash
arp -a
```

### Access another Mac over SSH

Enable Remote Login on the other Mac and replace `user` and `computerName.local` with its account name and hostname. Run either command from your local Mac.

**Open an interactive session** — Run commands on the remote Mac until you type `exit`.

```bash
ssh user@computerName.local
```

**Append a local file to a remote file** — Replace both paths. Running this twice appends the same content twice.

```bash
cat ~/Path/file.ext | ssh user@computerName.local "cat >> ~/Path/file.ext"
```

## Files and folders

### Copy files and folders

Use `cp` to copy a folder or select files by extension. Replace the example paths and check the destination for files with matching names, which `cp` can overwrite.

**Copy an entire folder** — The `-R` option includes all files and subfolders.

```bash
cp -R ~/Path/Folder /Destination
```

**Copy files by extension** — Replace `.ext` with the extension you want. The destination folder must already exist.

```bash
cp ~/Path/*.ext ~/Destination
```

### Set access and modification times

Replace `YYYYMMDDhhmm` with the year, month, day, hour and minute. The command creates an empty file if the path does not exist.

```bash
touch -t YYYYMMDDhhmm /Path/file.ext
```

## Disks

### Check disk usage

Show the total size of each non-hidden item in the current directory.

```bash
du -sh *
```

### Unmount a volume

Replace `insertname` with the volume name. Quote the full path if it contains spaces.

```bash
diskutil unmount /Volumes/insertname
```

### Overwrite free space on a legacy disk

> **Warning** — Verify the disk identifier first. This command writes across the selected volume’s free space. It is unreliable on SSDs and may be unsupported on APFS.

```bash
diskutil secureErase freespace 1 /dev/disk3s4
```

## Finder and preferences

### Show hidden files in Finder

Enable hidden files, then restart Finder to apply the change.

```bash
defaults write com.apple.finder AppleShowAllFiles YES
killall Finder
```

### Window resize speed

Choose one command to change the global window resize animation or restore the system default.

**Set the animation duration to 0.003 seconds**

```bash
defaults write -g NSWindowResizeTime -float 0.003
```

**Restore the default duration**

```bash
defaults delete -g NSWindowResizeTime
```

## System utilities

### Restore app execute permissions

For a trusted app with missing execute permissions, replace `App_name.app` with its name and run this from the folder containing the app.

```bash
chmod +x App_name.app/Contents/MacOS/*
```

### Display an alert

Replace `<title>` and `<message>`. The Mac speaks the title while displaying the message.

```bash
osascript -e 'say "<title>" without waiting until completion' -e 'tell application "System Events"' -e 'activate' -e 'display alert "<message>"' -e 'end tell'
```

### Clear CloudKit metadata caches

> **Warning** — This deletes matching local cache files and stops `cloudd`. It can interrupt iCloud syncing and does not restart Finder.

```bash
rm ~/Library/Caches/CloudKit/CloudKitMetadata*;killall cloudd
```
