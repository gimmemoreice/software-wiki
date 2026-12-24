Show the IPv4 address of interface `en0`. Your active interface may have another name.
`ipconfig getifaddr en0`

List cached IPv4 address mappings from the ARP table. Devices outside the cache will be missing.
`arp -a`

Add execute permission to files in a trusted app’s MacOS folder if the executable bit is missing.
`chmod +x App_name.app/Contents/MacOS/*`

Unmount the named volume. Replace the example mount path first.

diskutil unmount /Volumes/insertname

**Legacy free-space overwrite.** Verify the disk identifier first. This can write across all free space on the selected volume. It is unreliable for SSDs and may be unsupported on APFS.

diskutil secureErase freespace 1 /dev/disk3s4

Show hidden files in Finder, then restart Finder to apply the preference.

defaults write com.apple.finder AppleShowAllFiles YES

killall Finder

The first command sets a global window resize preference. The second removes the override. Run them separately.
```
defaults write -g NSWindowResizeTime -float 0.003
defaults delete -g NSWindowResizeTime
```

Show disk usage for each non-hidden item in the current directory.
`du -sh *`

COPY FILES:
```
cp -R ~/Path/Folder /Destination
cp ~/Path/*.ext ~/Destination
```

LOGIN IN OTHER MAC:
`ssh user@computerName.local`

Append a local file to a remote file over SSH. Running this twice appends the same content twice.
`cat ~/Path/file.ext | ssh user@computerName.local "cat >> ~/Path/file.ext"`

Speak the title and display an alert with the supplied message.
`osascript -e 'say "<title>" without waiting until completion' -e 'tell application "System Events"' -e 'activate' -e 'display alert "<message>"' -e 'end tell'`

Set the file’s access and modification times using a four-digit year, month, day, hour and minute. The command creates an empty file if the path does not exist.
`touch -t YYYYMMDDhhmm /Path/file.ext`

**CloudKit cache cleanup.** This deletes matching local metadata cache files and stops `cloudd`. It can interrupt iCloud syncing. It does not restart Finder.
`rm ~/Library/Caches/CloudKit/CloudKitMetadata*;killall cloudd`