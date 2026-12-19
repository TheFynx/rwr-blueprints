#!/usr/bin/env bash
# Install or refresh the user-level Spotify Soloist service for TheFynx
# Spotify. Soloist is the local receiver that works when Spotify refuses
# librespot audio keys. The API key and the one-time Connect pairing are
# personal and stay manual; once a key exists this script enables the unit.
set -euo pipefail

config_root=${XDG_CONFIG_HOME:-"$HOME/.config"}
data_root=${XDG_DATA_HOME:-"$HOME/.local/share"}
unit_dir="$config_root/systemd/user"
unit_file="$unit_dir/soloist.service"
key_file="$data_root/soloist/credentials/api_key"

if [[ -x /usr/bin/soloist ]]; then
  soloist_bin=/usr/bin/soloist
elif [[ -x "$HOME/.local/bin/soloist" ]]; then
  soloist_bin="$HOME/.local/bin/soloist"
elif command -v soloist >/dev/null 2>&1; then
  soloist_bin=$(command -v soloist)
else
  echo "soloist.sh: spotify-soloist-bin is not installed; skipping unit setup" >&2
  exit 0
fi

install -d -m 755 -- "$unit_dir"
temporary=$(mktemp "$unit_dir/.soloist.service.XXXXXX")
trap 'rm -f -- "$temporary"' EXIT
cat >"$temporary" <<UNIT
[Unit]
Description=TheFynx Spotify local receiver (Spotify Soloist)
After=graphical-session.target sound.target
Wants=sound.target

[Service]
Type=simple
ExecStart=$soloist_bin --device-name "TheFynx Spotify"
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
UNIT
chmod 644 -- "$temporary"
if [[ -f $unit_file ]] && cmp -s -- "$temporary" "$unit_file"; then
  rm -f -- "$temporary"
else
  mv -f -- "$temporary" "$unit_file"
  trap - EXIT
fi

if command -v systemctl >/dev/null 2>&1; then
  systemctl --user daemon-reload >/dev/null 2>&1 || true
  if [[ -s $key_file ]]; then
    systemctl --user enable --now soloist.service >/dev/null 2>&1 || true
    echo "soloist.sh: ensured soloist.service is enabled"
  else
    echo "soloist.sh: soloist.service installed; generate a Soloist API key at https://developer.spotify.com/dashboard/soloist, run 'soloist setup-api-key', pair with 'soloist --device-name \"TheFynx Spotify\" --pair', then 'systemctl --user enable --now soloist.service'"
  fi
fi
