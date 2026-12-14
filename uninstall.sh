#!/bin/bash
# btblock-remove: turn btblock off for every account and delete the shared list.
# Run:  sudo btblock-remove        (then  brew uninstall --cask btblock  if you like)
set -u
[ "$(id -u)" = 0 ] || { echo "Run with sudo: sudo $(basename "$0")"; exit 1; }
SHARE="/Library/Application Support/btblock"
for uid in $(ps -axo uid=,comm= | awk '/loginwindow/{print $1}' | sort -u); do
  for a in watcher menubar; do launchctl bootout "gui/$uid/com.btblock.$a" 2>/dev/null; done
done
rm -f /Library/LaunchAgents/com.btblock.watcher.plist /Library/LaunchAgents/com.btblock.menubar.plist
[ -L /usr/local/bin/btblock ] && [ "$(readlink /usr/local/bin/btblock)" = "$SHARE/btblock" ] && rm -f /usr/local/bin/btblock
rm -rf "$SHARE"
echo "btblock is off for all accounts. SwiftBar may still be open: quit it from its menu."
