# macOS

[Networking](#networking) · [Applications](#applications) · [Disks](#disks) · [Finder and preferences](#finder-and-preferences) · [Files](#files) · [SSH](#ssh) · [System utilities](#system-utilities)

## Networking

### Find your local IP address

Show the IPv4 address of `en0`. Replace it with your active network interface if needed.

```bash
ipconfig getifaddr en0
```

### View the ARP cache

List cached IPv4 addresses and their hardware addresses. Devices outside the cache will be missing.

```bash
arp -a
```

## Applications

### Restore app execute permissions

For a trusted app with missing execute permissions, replace `App_name.app` with its name and run this from the folder containing the app.

```bash
chmod +x App_name.app/Contents/MacOS/*
```

## Disks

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

### Check disk usage

Show the total size of each non-hidden item in the current directory.

```bash
du -sh *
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

## Files

### Copy a folder

Copy a folder and its contents recursively. Replace both example paths first.

```bash
cp -R ~/Path/Folder /Destination
```

### Copy files by extension

Replace `.ext` with the extension you want to copy. The destination folder must already exist.

```bash
cp ~/Path/*.ext ~/Destination
```

### Set access and modification times

Replace `YYYYMMDDhhmm` with the year, month, day, hour and minute. The command creates an empty file if the path does not exist.

```bash
touch -t YYYYMMDDhhmm /Path/file.ext
```

## SSH

### Connect to another Mac

Start an SSH session using the remote account name and host. Remote Login must be enabled on the other Mac.

```bash
ssh user@computerName.local
```

### Append a file over SSH

Append a local file to a remote file. Running this twice appends the same content twice.

```bash
cat ~/Path/file.ext | ssh user@computerName.local "cat >> ~/Path/file.ext"
```

## System utilities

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
