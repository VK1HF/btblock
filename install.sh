#!/bin/bash
# btblock-setup: turn btblock on for every account on this Mac.
# Run:  sudo btblock-setup        (or  sudo ./install.sh  from a clone)
set -eu
[ "$(id -u)" = 0 ] || { echo "Run with sudo: sudo $(basename "$0")"; exit 1; }
SRC="$(cd "$(dirname "$(realpath "$0")")" && pwd)"
SHARE="/Library/Application Support/btblock"
RUN="$SHARE/btblock"                 # what launchd and the menu run
AGENTS="/Library/LaunchAgents"
U="${SUDO_USER:-}"; UID_="${SUDO_UID:-}"

BLUEUTIL=""; for p in /opt/homebrew/bin/blueutil /usr/local/bin/blueutil; do [ -x "$p" ] && BLUEUTIL="$p" && break; done
[ -n "$BLUEUTIL" ] || { echo "blueutil missing: brew install blueutil"; exit 1; }
[ -d /Applications/SwiftBar.app ] || echo "Note: no menu-bar icon until you run: brew install --cask swiftbar"

mkdir -p "$SHARE/swiftbar"; chmod 755 "$SHARE" "$SHARE/swiftbar"
case "$SRC" in
  */Cellar/btblock/*)   # Homebrew: link to the stable opt path so 'brew upgrade' updates everyone
    OPT="${SRC%%/Cellar/*}/opt/btblock/libexec"
    echo "• Linking to Homebrew's copy ($OPT)"
    ln -sfn "$OPT/btblock" "$RUN"
    ln -sfn "$OPT/btblock.5s.py" "$SHARE/swiftbar/btblock.5s.py" ;;
  *)
    echo "• Copying from $SRC"
    install -m 755 -o root -g wheel "$SRC/btblock" "$RUN"
    install -m 755 -o root -g wheel "$SRC/btblock.5s.py" "$SHARE/swiftbar/btblock.5s.py"
    # command-line access when not installed by Homebrew
    if [ ! -e /usr/local/bin/btblock ]; then mkdir -p /usr/local/bin; ln -s "$RUN" /usr/local/bin/btblock; fi ;;
esac

# Earlier test versions left a plain copy here; Homebrew's own link is left alone.
if [ -f /usr/local/bin/btblock ] && [ ! -L /usr/local/bin/btblock ] && grep -q '^# btblock' /usr/local/bin/btblock; then
  rm -f /usr/local/bin/btblock
fi

echo "• Shared block list: $SHARE/blocked"
if [ ! -f "$SHARE/blocked" ]; then
  if [ -n "$U" ] && [ -f "/Users/$U/.config/btblock/blocked" ]; then cp "/Users/$U/.config/btblock/blocked" "$SHARE/blocked"
  else : > "$SHARE/blocked"; fi
fi
chmod 666 "$SHARE/blocked"           # any account can block/unblock

echo "• Login agents in $AGENTS"
plist() {  # label, argument
cat > "$AGENTS/com.btblock.$1.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.btblock.$1</string>
  <key>ProgramArguments</key><array><string>$RUN</string><string>$2</string></array>
  <key>EnvironmentVariables</key><dict><key>PATH</key><string>$(dirname "$BLUEUTIL"):/usr/bin:/bin:/usr/sbin:/sbin</string></dict>
  <key>LimitLoadToSessionType</key><string>Aqua</string>
  <key>RunAtLoad</key><true/>
  $3
</dict></plist>
P
chown root:wheel "$AGENTS/com.btblock.$1.plist"; chmod 644 "$AGENTS/com.btblock.$1.plist"
}
plist watcher watch '<key>KeepAlive</key><true/><key>ThrottleInterval</key><integer>10</integer>'
plist menubar menubar ''

if [ -n "$U" ] && [ -n "$UID_" ]; then
  # tidy the very first per-user test version, if present
  launchctl bootout "gui/$UID_/com.$U.btblock" 2>/dev/null || true
  rm -f "/Users/$U/Library/LaunchAgents/com.$U.btblock.plist" "/Users/$U/Library/Application Support/SwiftBar/Plugins/btblock.5s.py"
  [ -f "/Users/$U/bin/btblock" ] && grep -q '^# btblock' "/Users/$U/bin/btblock" && rm -f "/Users/$U/bin/btblock"

  echo "• Starting it now for $U"
  for a in watcher menubar; do
    launchctl bootout "gui/$UID_/com.btblock.$a" 2>/dev/null || true
    launchctl bootstrap "gui/$UID_" "$AGENTS/com.btblock.$a.plist"
  done
fi

echo
echo "Done. Every account gets the menu-bar icon and the watcher at login."
echo "Other accounts: allow the Bluetooth prompt the first time it appears."
