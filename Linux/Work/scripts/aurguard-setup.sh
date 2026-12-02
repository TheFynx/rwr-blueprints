#!/bin/bash
# aurguard (AhmadRun/aurguard): post-install malware scanning for AUR
# packages, from the project's own signed pacman repository. Runs elevated and
# idempotently; every guard is checked so a second pass changes nothing.
set -euo pipefail

AURGUARD_KEY="B3FAACFC12BC59A4AD81EDCD3748D960BF3FBA87"
KEY_URL="https://raw.githubusercontent.com/AhmadRun/aurguard/main/aurguard-signing.asc"
REPO_BLOCK="[aurguard]\nServer = https://github.com/AhmadRun/aurguard/releases/latest/download\n"

# 1. Trust and locally sign the aurguard pacman key.
if ! pacman-key --list-keys "$AURGUARD_KEY" >/dev/null 2>&1; then
    echo "Importing and lsigning the aurguard signing key..."
    tmp_key=$(mktemp)
    curl -fsSL "$KEY_URL" -o "$tmp_key"
    pacman-key --add "$tmp_key"
    rm -f "$tmp_key"
    pacman-key --lsign-key "$AURGUARD_KEY"
fi

# 2. Add the signed [aurguard] repository once.
if ! grep -q '^\[aurguard\]' /etc/pacman.conf; then
    echo "Adding [aurguard] to /etc/pacman.conf..."
    printf "\n$REPO_BLOCK" >> /etc/pacman.conf
fi

# 3. Install aurguard from the signed repo (DB refresh needed on first sight
# of the new repository; later updates arrive with ordinary pacman -Syu).
if ! pacman -Qi aurguard >/dev/null 2>&1; then
    echo "Installing aurguard from its signed repository..."
    pacman -Sy --noconfirm aurguard
fi

# 4. Turn on the per-user scan timers (6h feed updates + a daily scan).
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ] && id "$SUDO_USER" >/dev/null 2>&1; then
    runuser -u "$SUDO_USER" -- aurguard enable
else
    aurguard status || true
fi

echo "aurguard OK. Scans run from user systemd timers; see: aurguard status"
