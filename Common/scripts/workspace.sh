#!/usr/bin/env bash
# Unraid workspace over Tailscale (SMB), mounted on demand at /mnt/dropbox.
# Runs elevated. Opt-in via the workspace profile; idempotent.
#
# No server address or share name is stored in this repo. Set both for the run:
#   UNRAID_HOST=... UNRAID_SHARE=... rwr all --profile workspace
# UNRAID_MOUNT and UNRAID_WORKSPACE default to /mnt/dropbox and workspace.
set -euo pipefail

TARGET_USER="${SUDO_USER:-levi}"
if [[ -z ${UNRAID_HOST:-} ]]; then
	echo "set UNRAID_HOST to the server Tailscale address" >&2
	exit 1
fi
if [[ -z ${UNRAID_SHARE:-} ]]; then
	echo "set UNRAID_SHARE to the share name" >&2
	exit 1
fi
HOST="$UNRAID_HOST"
SHARE="$UNRAID_SHARE"
MNT="${UNRAID_MOUNT:-/mnt/dropbox}"
SUBDIR="${UNRAID_WORKSPACE:-workspace}"
U=$(id -u "$TARGET_USER")
G=$(id -g "$TARGET_USER")

# The Arch scripts processor runs before packages, so the package entry alone
# is too late for the first run. Install it here when it is missing.
if ! command -v mount.cifs >/dev/null 2>&1; then
	if ! command -v pacman >/dev/null 2>&1; then
		echo "mount.cifs is missing and pacman is not available to install cifs-utils" >&2
		exit 1
	fi
	pacman -S --needed --noconfirm cifs-utils
fi

mkdir -p "$MNT"

# Match on the target via findmnt: formatting in fstab varies, and an entry
# added by hand (a different host or share) should not be duplicated.
if ! findmnt --fstab -n -T "$MNT" >/dev/null; then
	echo "//${HOST}/${SHARE} ${MNT} cifs guest,uid=${U},gid=${G},iocharset=utf8,file_mode=0664,dir_mode=0775,nofail,_netdev,x-systemd.automount,x-systemd.idle-timeout=10min 0 0" >> /etc/fstab
	echo "fstab: added ${MNT}"
fi

systemctl daemon-reload
systemctl start "$(systemd-escape -p --suffix=automount "$MNT")" 2>/dev/null || true

# Not fatal: a laptop off the tailnet gets the entry now and mounts on the
# first access once Tailscale is up. The link script below skips until then.
if ls "$MNT/$SUBDIR" >/dev/null 2>&1; then
	echo "workspace mounted: ${MNT}/${SUBDIR}"
else
	echo "workspace not reachable right now (${HOST}); the mount stays on demand" >&2
fi
