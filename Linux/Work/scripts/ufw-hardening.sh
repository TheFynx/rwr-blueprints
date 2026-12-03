#!/bin/bash
# Office requirement: the firewall must be on, deny inbound by default.
# Idempotent: every pass converges to the same state. Runs before the
# services stage (scripts stage runs first in the init order), but Docker's
# own iptables traffic flows through DOCKER/FORWARD chains, not host INPUT.
# The one rule that keeps both happy: ufw default allow routed, so the
# default forward policy does not drop container traffic.
set -euo pipefail

if ! command -v ufw >/dev/null 2>&1; then
    echo "FAIL: ufw is not installed" >&2
    exit 1
fi

state="$(ufw status | awk 'NR==1 {print $2}')"

# Deny-in, allow-out, allow forwarded (Docker's FORWARD chain still governs
# what actually leaves the container).
if [ "$state" = "active" ]; then
    echo "ufw already active; refreshing routed policy only"
    ufw default allow routed
else
    echo "Enabling ufw with deny incoming / allow outgoing / allow routed..."
    ufw default deny incoming
    ufw default allow outgoing
    ufw default allow routed
    ufw --force enable
fi

# ufw --force enable leaves the unit behind; ensure it starts at boot.
systemctl enable ufw.service >/dev/null 2>&1 || true
