#!/usr/bin/python3
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>false</swiftbar.hideSwiftBar>
# Menu-bar front end for ~/bin/btblock
import json, os, subprocess

HOME = os.path.expanduser("~")
BTBLOCK = "/Library/Application Support/btblock/btblock"
BLOCKLIST = "/Library/Application Support/btblock/blocked"
LOG = os.path.join(HOME, "Library", "Logs", "btblock.log")
AUDIO = {"Headphones", "Headset", "Speaker", "Loudspeaker", "Portable Audio", "Car Audio", "HiFi Audio"}

try:
    blocked = {l.strip().lower() for l in open(BLOCKLIST) if l.strip()}
except FileNotFoundError:
    blocked = set()

out = subprocess.run(["system_profiler", "SPBluetoothDataType", "-json"],
                     capture_output=True, text=True).stdout
info = json.loads(out)["SPBluetoothDataType"][0]
devices = []
for group, connected in (("device_connected", True), ("device_not_connected", False)):
    for entry in info.get(group, []):
        for name, v in entry.items():
            addr = (v.get("device_address") or "").lower().replace(":", "-")
            if addr:
                devices.append((name, addr, connected, v.get("device_minorType") in AUDIO))
devices.sort(key=lambda d: d[0].lower())

def item(name, addr, connected, indent=""):
    if addr in blocked:
        title, sym = f"{name} — blocked", "hand.raised.fill"
    else:
        title, sym = name + ("  (connected)" if connected else ""), "checkmark.circle" if connected else "circle"
    tip = "Click to allow" if addr in blocked else "Click to block"
    return (f"{indent}{title} | sfimage={sym} tooltip='{tip}' bash='{BTBLOCK}' "
            f"param1=toggle param2={addr} terminal=false refresh=true")

# Menu-bar icon
print("| sfimage=headphones" if not blocked else f"{len(blocked)} | sfimage=hand.raised.fill")
print("---")
print("Headphones & speakers | size=11")
for d in devices:
    if d[3]:
        print(item(*d[:3]))
others = [d for d in devices if not d[3]]
if others:
    print("---")
    print("Other devices")
    for d in others:
        print(item(*d[:3], indent="--"))
print("---")
running = subprocess.run(["launchctl", "print", f"gui/{os.getuid()}/com.btblock.watcher"],
                         capture_output=True).returncode == 0
print(f"Watcher: {'running' if running else 'stopped'} | size=11 color=gray")
print(f"Open log | bash=/usr/bin/open param1=-t param2='{LOG}' terminal=false")
