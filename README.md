# btblock

Stop chosen Bluetooth devices (headphones, usually) from connecting to your Mac, **without unpairing them** and **without turning Bluetooth off**. Your keyboard, mouse and everything else keep working.

A menu-bar icon lists your devices; click one to block or allow it. It works for every account on the Mac and survives restarts.

## Install

```bash
brew install --cask vk1hf/tap/btblock   # also installs blueutil and SwiftBar
sudo btblock-setup                      # turn it on for all accounts
```

The first time, macOS may ask to allow Bluetooth access. Each account allows it once.

## Use

Click the 🎧 icon in the menu bar, or from Terminal:

```bash
btblock list              # ✋ = blocked, ● = connected
btblock block bose        # any part of the name works
btblock unblock bose
btblock status
```

## How it works

A small background job runs in each logged-in account and checks every 3 seconds. If a blocked device has connected, it disconnects it, using [blueutil](https://github.com/toy/blueutil). The block list lives in `/Library/Application Support/btblock/blocked` and is shared by all accounts. Each account's log is `~/Library/Logs/btblock.log`.

It only acts while someone is logged in. Headphones can't connect before then anyway.

## Update / remove

```bash
brew upgrade --cask btblock                 # all accounts pick it up
sudo btblock-remove && brew uninstall --cask btblock
```
