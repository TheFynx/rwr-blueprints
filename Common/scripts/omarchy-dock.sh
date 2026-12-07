#!/usr/bin/env bash
# Keep the Omarchy app dock off. Written straight into shell.json, the same
# way laptop-idle.sh converges shell timings: the shell hot-reloads the file,
# so an already-used desktop converges without a restart or shell IPC.
# Idempotent: an already-off dock is left untouched.
set -euo pipefail

SHELL_JSON="${HOME}/.config/omarchy/shell.json"
DISTRIBUTION="${OMARCHY_PATH:-/usr/share/omarchy}"

log() { echo "omarchy-dock: $*"; }

if ! command -v jq >/dev/null; then
	log "jq unavailable; cannot edit $SHELL_JSON"
	exit 1
fi

# A fresh machine may not have shell.json yet. Seed it from the installed
# default so the first provisioning pass already lands the preference; the
# configuration stage later merges its declared keys into this same file.
if [[ ! -f $SHELL_JSON ]]; then
	default="${DISTRIBUTION}/config/omarchy/shell.json"
	if [[ ! -f $default ]]; then
		log "no shell.json and no installed default; nothing to do"
		exit 0
	fi
	mkdir -p "$(dirname "$SHELL_JSON")"
	cp "$default" "$SHELL_JSON"
fi

current="$(jq -r '.dock.visibility // empty' "$SHELL_JSON")"
if [[ $current == "off" ]]; then
	exit 0
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

jq '.dock = ((.dock // {}) | .visibility = "off")' "$SHELL_JSON" > "$tmp"
mv "$tmp" "$SHELL_JSON"

log "shell.json: dock.visibility=off"
log "the shell hot-reloads shell.json on save; no restart needed"
