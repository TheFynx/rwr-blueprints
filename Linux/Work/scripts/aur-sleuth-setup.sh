#!/bin/bash
# aur-sleuth (mgalgs/aur-sleuth): pre-install LLM audit for AUR packages,
# from source (keeps the AUR footprint at zero). User level, no sudo. Backend
# is the LOCAL ollama instance: no hosted API, no keys, no data leaving the
# machine outside the PKGBUILD text sent to the model.
set -euo pipefail

dest="${HOME}/git/aur-sleuth"

if [ ! -d "$dest/.git" ]; then
    echo "Cloning aur-sleuth into $dest..."
    mkdir -p "$(dirname "$dest")"
    git clone https://github.com/mgalgs/aur-sleuth.git "$dest"
fi

if [ ! -x "${HOME}/.local/bin/aur-sleuth" ]; then
    echo "Installing aur-sleuth (user-local, PREFIX=\$HOME/.local)..."
    make -C "$dest" install "PREFIX=${HOME}/.local"
fi

# Local-first backend config; an existing file is never overwritten.
conf="${HOME}/.config/aur-sleuth.conf"
if [ ! -f "$conf" ]; then
    echo "Writing $conf with the local ollama backend..."
    mkdir -p "$HOME/.config"
    cat >"$conf" <<'EOF'
[default]
# Local Ollama backend: no hosted API, no external API keys.
OPENAI_API_KEY = ollama
OPENAI_BASE_URL = http://localhost:11434/v1
OPENAI_MODEL = llama3.1:8b
MAX_LLM_JOBS = 1
AUDIT_FAILURE_FATAL = false
EOF
fi

# Route every future AUR install through the audit wrapper. Reversible with
# `yay --makepkg makepkg --save`.
if command -v yay >/dev/null 2>&1; then
    yay --makepkg makepkg-with-sleuthing --save >/dev/null 2>&1 || true
fi

echo "aur-sleuth OK. Audit an AUR package with: aur-sleuth <package>"
