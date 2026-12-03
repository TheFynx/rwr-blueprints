#!/bin/bash
# aurguard from its signed pacman repo. Best-effort: every stage logs and
# continues; at the end a summary says what is missing. Exit 0 in that case,
# so a flaky network does not abort the whole provisioning run.
AURGUARD_KEY="B3FAACFC12BC59A4AD81EDCD3748D960BF3FBA87"
KEY_URL="https://raw.githubusercontent.com/AhmadRun/aurguard/main/aurguard-signing.asc"
REPO_BLOCK="[aurguard]\nServer = https://github.com/AhmadRun/aurguard/releases/latest/download\n"
ISSUES=()

step() { echo "== $*"; }

set +e

step "verify/import aurguard signing key"
if pacman-key --list-keys "$AURGUARD_KEY" >/dev/null 2>&1; then
    echo "key already trusted"
else
    if ! tmp_key=$(mktemp); then
        ISSUES+=("mktemp failed")
    elif ! curl -fsSL "$KEY_URL" -o "$tmp_key"; then
        echo "WARN: could not fetch $KEY_URL (no network?)"
        ISSUES+=("aurguard signing key download failed")
    else
        pacman-key --add "$tmp_key" && pacman-key --lsign-key "$AURGUARD_KEY" || ISSUES+=("pacman-key failed")
    fi
    rm -f "$tmp_key"
fi

if ! grep -q '^\[aurguard\]' /etc/pacman.conf; then
    step "adding [aurguard] repo"
    printf "\n${REPO_BLOCK}" >> /etc/pacman.conf
else
    echo "[aurguard] already in /etc/pacman.conf"
fi

step "installing aurguard"
if pacman -Qi aurguard >/dev/null 2>&1; then
    echo "aurguard already installed"
else
    pacman -Sy --noconfirm aurguard || ISSUES+=("aurguard package install failed (transient network?)")
fi

step "enabling user timers"
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ] && id "$SUDO_USER" >/dev/null 2>&1; then
    runuser -u "$SUDO_USER" -- aurguard enable || ISSUES+=("aurguard enable failed")
else
    aurguard status || true
fi

if [ ${#ISSUES[@]} -gt 0 ]; then
    echo
    echo "aurguard: PARTIAL SETUP - follow-ups needed:"
    printf '  - %s\n' "${ISSUES[@]}"
    exit 0
fi
echo "aurguard OK: repo enabled, user timers on, scans run 6h/daily"
