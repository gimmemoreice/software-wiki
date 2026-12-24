GET OWN IP ADDRESS:
`ipconfig getifaddr en0`

FIND IP ADRESSES IN NETWORK:
`arp -a`

APP CAN’T BE OPENED:
`chmod +x App_name.app/Contents/MacOS/*`

diskutil unmount /Volumes/insertname

diskutil secureErase freespace 1 /dev/disk3s4

defaults write com.apple.finder AppleShowAllFiles YES

killall Finder

WINDOW RESIZE ANIMATION SPEED
```
defaults write -g NSWindowResizeTime -float 0.003
defaults delete -g NSWindowResizeTime
```

DISK USAGE
`du -sh *`

COPY FILES:
```
cp -R ~/Path/Folder /Destination
cp ~/Path/*.ext ~/Destination
```

LOGIN IN OTHER MAC:
`ssh user@computerName.local`

SEND FILE TO OTHER MAC:
`cat ~/Path/file.ext | ssh user@computerName.local "cat >> ~/Path/file.ext"`

POP UP WINDOW:
`osascript -e 'say "<title>" without waiting until completion' -e 'tell application "System Events"' -e 'activate' -e 'display alert "<message>"' -e 'end tell'`

MODIFY CREATION DATE:
`touch -t YYYYMMDDhhmm /Path/file.ext`

REFRESH SLOW FINDER
`rm ~/Library/Caches/CloudKit/CloudKitMetadata*;killall cloudd`