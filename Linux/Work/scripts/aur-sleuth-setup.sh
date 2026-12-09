#!/bin/bash
# aur-sleuth from source per its upstream README. Best-effort; never aborts
# the run. Summary at the end says what is missing (usually the local ollama
# model; import it later if the audit reports an unknown model).
#
# The audit model is flint 1.1, chosen for speed: it runs about 30 tokens per
# second on this GPU where the previous 8B model managed 10. The tradeoff is a
# weaker audit, and an audit that misses something is not fatal here
# (AUDIT_FAILURE_FATAL=false).
#
# The tag below has to match what `ollama list` shows on the machine. Ollama
# normalises names, so confirm the tag there before changing this line: the
# script rewrites an existing config to whatever this file says.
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
OPENAI_MODEL = flint-1.1:40B-a2b-q4_K_M
MAX_LLM_JOBS = 1
AUDIT_FAILURE_FATAL = false
EOF
fi

# An existing config keeps the machine honest after the model changed: rewrite
# the model line and leave every other key alone. This is the one field rwr
# owns; the README says where to edit if the backend moves.
conf="${HOME}/.config/aur-sleuth.conf"
if [ -f "$conf" ] && grep -q '^OPENAI_MODEL' "$conf"; then
    if ! grep -q '^OPENAI_MODEL = flint-1.1:40B-a2b-q4_K_M$' "$conf"; then
        step "pointing the audit at flint 1.1"
        sed -i 's|^OPENAI_MODEL.*|OPENAI_MODEL = flint-1.1:40B-a2b-q4_K_M|' "$conf"
    fi
elif [ -f "$conf" ]; then
    printf 'OPENAI_MODEL = flint-1.1:40B-a2b-q4_K_M\n' >> "$conf"
fi

if command -v yay >/dev/null 2>&1 && command -v makepkg-with-sleuthing >/dev/null 2>&1; then
    step "routing yay through the sleuth wrapper"
    yay --makepkg makepkg-with-sleuthing --save >/dev/null 2>&1 \
        && echo "yay makepkg wrapper set" \
        || { echo "WARN: could not persist yay's makepkg setting"; FAILED=1; }
fi

if [ "$FAILED" = "0" ]; then
    echo "aur-sleuth OK. Audits run on 'yay -S <pkg>' with the local flint 1.1 model."
else
    echo "aur-sleuth: PARTIAL install (see above). The work laptop still works; AUR installs just happen without the LLM audit until finished."
fi
exit 0
