#!/usr/bin/env bash
# Updates + firewall. FileVault is intentionally NOT enabled
# (it blocks unattended boot after a power cut).
set -euo pipefail

echo "Installing macOS updates (may reboot if you add -R)..."
sudo softwareupdate -ia

echo "Turning on the firewall + stealth mode..."
FW=/usr/libexec/ApplicationFirewall/socketfilterfw
sudo "$FW" --setglobalstate on
sudo "$FW" --setstealthmode on

echo "Firewall status:"; sudo "$FW" --getglobalstate
