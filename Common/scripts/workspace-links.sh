#!/usr/bin/env bash
# ~/workspace -> the Unraid share's workspace folder. Runs elevated after
# workspace.sh. Idempotent, and skips when the share is not mounted so a
# laptop off the tailnet keeps no dangling link.
set -euo pipefail

TARGET_USER="${SUDO_USER:-levi}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
MNT="${UNRAID_MOUNT:-/mnt/dropbox}"
SUBDIR="${UNRAID_WORKSPACE:-workspace}"
SRC="${MNT}/${SUBDIR}"
DST="${TARGET_HOME}/workspace"

if [ ! -d "$SRC" ]; then
	echo "skipping ~/workspace: ${SRC} is not mounted (Tailscale down?)" >&2
	exit 0
fi

if [ -L "$DST" ]; then
	[ "$(readlink -f "$DST")" = "$(readlink -f "$SRC")" ] || ln -sfn "$SRC" "$DST"
elif [ -d "$DST" ]; then
	if [ -z "$(ls -A "$DST")" ]; then
		rmdir "$DST"
		ln -s "$SRC" "$DST"
	else
		echo "refusing: ${DST} is a non-empty real directory" >&2
		exit 1
	fi
elif [ -e "$DST" ]; then
	echo "refusing: ${DST} exists and is not a directory" >&2
	exit 1
else
	ln -s "$SRC" "$DST"
fi

echo "workspace link in place: ${DST} -> ${SRC}"
