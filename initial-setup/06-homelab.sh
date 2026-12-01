#!/usr/bin/env bash
# Homelab server settings. FileVault stays off so the Mac boots by itself.
# Asks for a hostname (leave empty to keep the current one),
# or pass it: NEW_HOSTNAME=homelab ./06-homelab.sh
set -uo pipefail
cd "$(dirname "$0")" || exit 1
source ./lib.sh

if [[ -z "${NEW_HOSTNAME+x}" ]]; then
  NEW_HOSTNAME=$(ui_input "New hostname (empty keeps $(scutil --get ComputerName 2>/dev/null))" "homelab")
fi

ui_info "Power: never sleep, restart after power failure, wake on LAN..."
sudo pmset -a sleep 0          # system never sleeps
sudo pmset -a disksleep 0
sudo pmset -a displaysleep 10  # screen can still turn off
sudo pmset -a autorestart 1    # boot again after a power cut
sudo pmset -a womp 1           # wake on network access
sudo pmset -a powernap 0

if [[ -n "${NEW_HOSTNAME:-}" ]]; then
  ui_info "Setting hostname to $NEW_HOSTNAME..."
  sudo scutil --set ComputerName "$NEW_HOSTNAME"
  sudo scutil --set HostName "$NEW_HOSTNAME"
  sudo scutil --set LocalHostName "$NEW_HOSTNAME"
fi

ui_info "Enabling SSH (Remote Login)..."
if ! sudo systemsetup -setremotelogin on; then
  ui_warn "Failed. Give Terminal 'Full Disk Access' (System Settings > Privacy & Security), then re-run."
  echo "Or turn it on by hand: System Settings > General > Sharing > Remote Login."
fi

cat <<'EOF'

Manual steps left:
  1. Auto-login: System Settings > Users & Groups > Automatic login.
     Without it, apps that start at login (like OrbStack) won't run after a reboot.
  2. Reserve a fixed IP for this Mac in your router (DHCP reservation).
  3. OrbStack > Settings > turn on "Start at login".
  4. Put your SSH public key in ~/.ssh/authorized_keys, then disable password login if you want.
EOF
