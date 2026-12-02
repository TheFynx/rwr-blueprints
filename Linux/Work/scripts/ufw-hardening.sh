#!/bin/bash
# Office requirement: password-protected lock on the desktop (declared in
# configuration/omarchy.cue) and a firewall. This script turns ufw on with deny
# inbound / allow outbound once; every later pass leaves the rules alone. The
# ufw and docker systemd units themselves come from services/services.cue.
set -euo pipefail

if ! command -v ufw >/dev/null 2>&1; then
    echo "FAIL: ufw is not installed" >&2
    exit 1
fi

state="$(ufw status | awk 'NR==1 {print $2}')"

if [ "$state" = "active" ]; then
    echo "OK: ufw is already active; leaving existing rules untouched."
else
    echo "Enabling ufw with deny incoming / allow outgoing defaults..."
    ufw default deny incoming
    ufw default allow outgoing
    ufw --force enable
fi

# ufw --force enable does not touch the unit; make sure it comes up at boot.
systemctl enable ufw.service >/dev/null 2>&1 || true
