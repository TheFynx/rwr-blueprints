#!/bin/bash
# aur-sleuth from source per its upstream README. Best-effort; never aborts
# the run. Summary at the end says what is missing (usually the local ollama
# model; pull it later with `ollama pull llama3.1:8b`).
set -u
FAILED=0
dest="${HOME}/git/aur-sleuth"

step() { echo "== $*"; }

step "cloning aur-sleuth"
if [ ! -d "$dest/.git" ]; then
    mkdir -p "$(dirname "$dest")"
    if ! git clone https://github.com/mgalgs/aur-sleuth.git "$dest"; then
        echo "WARN: could not clone aur-sleuth (network?). Skipping install."
        FAILED=1
    fi
else
    echo "already cloned at $dest"
fi

if [ "$FAILED" = "0" ] && [ ! -x "${HOME}/.local/bin/aur-sleuth" ]; then
    step "installing aur-sleuth"
    if ! make -C "$dest" install "PREFIX=${HOME}/.local"; then
        echo "WARN: install failed; run 'make -C $dest install PREFIX=\$HOME/.local' by hand"
        FAILED=1
    fi
fi

if [ ! -f "${HOME}/.config/aur-sleuth.conf" ]; then
    step "writing local-ollama backend config"
    mkdir -p "$HOME/.config"
    cat >"${HOME}/.config/aur-sleuth.conf" <<'EOF'
[default]
OPENAI_API_KEY = ollama
OPENAI_BASE_URL = http://localhost:11434/v1
OPENAI_MODEL = llama3.1:8b
MAX_LLM_JOBS = 1
AUDIT_FAILURE_FATAL = false
EOF
fi

if command -v yay >/dev/null 2>&1 && command -v makepkg-with-sleuthing >/dev/null 2>&1; then
    step "routing yay through the sleuth wrapper"
    yay --makepkg makepkg-with-sleuthing --save >/dev/null 2>&1 \
        && echo "yay makepkg wrapper set" \
        || { echo "WARN: could not persist yay's makepkg setting"; FAILED=1; }
fi

if [ "$FAILED" = "0" ]; then
    echo "aur-sleuth OK. Audits run on 'yay -S <pkg>'; needs the local model, e.g. 'ollama pull llama3.1:8b'."
else
    echo "aur-sleuth: PARTIAL install (see above). The work laptop still works; AUR installs just happen without the LLM audit until finished."
fi
exit 0
