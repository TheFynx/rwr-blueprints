#!/usr/bin/env bash
# rwr-blueprints setup helper: ask which machine this run is for, collect that
# shape's variables with defaults, then run that tree by name.
#
#   ./setup.sh        (from a checkout)
#   bash <(curl -fsSL https://raw.githubusercontent.com/TheFynx/rwr-blueprints/master/setup.sh)
#
# Never provisions root's home. Installs rwr when missing. Never captures
# secrets: ssh-keygen and pinentry prompt for passphrases during the run.
set -euo pipefail

REPO_URL="${RWR_BLUEPRINTS_URL:-https://github.com/TheFynx/rwr-blueprints.git}"
REPO_DIR="${RWR_BLUEPRINTS_DIR:-$HOME/git/thefynx/rwr-blueprints}"
RWR_INSTALL_URL="https://raw.githubusercontent.com/freehold-digital/rwr/refs/heads/master/install.sh"

fail() { echo "FAIL: $*" >&2; exit 1; }

# Never provision root's home: re-exec as the sudo-invoking user, or refuse.
if [ "$(id -u)" = 0 ]; then
    if [ -n "${SUDO_USER:-}" ]; then
        exec sudo -u "$SUDO_USER" env \
            HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)" \
            bash "$0" "$@"
    fi
    fail "refusing to provision root's home. Run this as the target user."
fi

# Prompts read the terminal even when stdin is a curl pipe.
# answer <prompt> <default> -> $ANSWER
answer() {
    local reply=""
    if [ -t 0 ]; then
        read -r -p "$1" reply || true
    else
        read -r -p "$1" reply 2>/dev/null < /dev/tty || true
    fi
    ANSWER="${reply:-$2}"
}

# Preset env vars win over prompts: var_or_ask NAME "prompt" "default"
var_or_ask() {
    local name="$1" current
    current="${!name:-}"
    if [ -n "$current" ]; then
        export "$name=$current"
        return
    fi
    answer "$2" "$3"
    export "$name=$ANSWER"
}

# Locate this repo: a checkout when the script itself is one, else clone.
self="${BASH_SOURCE[0]:-}"
if [ -n "$self" ] && [ -f "$self" ]; then
    self_dir="$(cd "$(dirname "$self")" && pwd)"
    [ -f "$self_dir/manifest.cue" ] && REPO_DIR="$self_dir"
fi
if [ ! -f "$REPO_DIR/manifest.cue" ]; then
    mkdir -p "$(dirname "$REPO_DIR")"
    if [ -d "$REPO_DIR/.git" ]; then
        echo "Updating $REPO_DIR"
        git -C "$REPO_DIR" pull --ff-only >/dev/null 2>&1 || true
    else
        echo "Cloning the blueprints into $REPO_DIR"
        git clone "$REPO_URL" "$REPO_DIR"
    fi
fi

# Install rwr when missing (the installer asks for sudo on its own).
if ! command -v rwr >/dev/null 2>&1; then
    answer "rwr is not installed. Install it now via rwr's signed installer? [Y/n] " "y"
    case "$ANSWER" in y|Y|"")
        curl -sSL "$RWR_INSTALL_URL" | sudo bash
        ;;
    *) fail "install rwr first: github.com/freehold-digital/rwr" ;;
    esac
fi

echo
echo "What is this run for?"
answer "  [w] work · [o] omarchy (personal) · [a] animation · [h] general arch — choice [w] " "w"
shape="$ANSWER"

# The answer picks the tree: the manifest names are work, omarchy, animation
# and arch. An unrecognized answer leaves the name empty, and rwr falls back
# to its own configuration picker.
case "$shape" in
    w|W|work|Work) config_name="work" ;;
    o|O|omarchy|Omarchy) config_name="omarchy" ;;
    a|A|animation|Animation) config_name="animation" ;;
    h|H|arch|Arch) config_name="arch" ;;
    *) config_name="" ;;
esac

# Exported for every tree. RWR_USERNAME overrides the account the users
# blueprints would otherwise shape, so the answer should be this machine's own
# login name - hence $USER as the default, not a name from the repository.
var_or_ask RWR_USERNAME "username for this run (RWR_USERNAME, Enter for $USER) " "$USER"

case "$shape" in
    w|W)
        var_or_ask RWR_WORKGITNAME "work git name (RWR_WORKGITNAME, Enter for 'Levi Smith') " "Levi Smith"

        # Required and without any default: the work identity is never stored
        # in this repo, not even as a placeholder.
        email="${RWR_WORKGITEMAIL:-}"
        for _ in 1 2 3; do
            [ -n "$email" ] && break
            answer "work git email (RWR_WORKGITEMAIL, required - no default) [] " ""
            email="$ANSWER"
            [ -n "$email" ] || echo "  (required - work commits need a real address)"
        done
        [ -n "$email" ] || fail "no work email given; re-run and type one (or export RWR_WORKGITEMAIL)"
        export RWR_WORKGITEMAIL="$email"

        if [ -z "${RWR_WORKGITKEY:-}" ]; then
            echo "work GPG signing key: [g] generate a new one now · [e] enter an existing fingerprint ·"
            answer "  [s] skip (work commits stay unsigned until a key exists) — choice [s] " "s"
            case "$ANSWER" in
                g|G)
                    command -v gpg >/dev/null 2>&1 || fail "gnupg is missing; re-run after installing it"
                    echo "Generating an ed25519 signing key for \"$RWR_WORKGITNAME <$RWR_WORKGITEMAIL>\""
                    echo "(passphrase prompt comes from gpg/pinentry; it stays in your agent)"
                    gpg --quick-generate-key "$RWR_WORKGITNAME <$RWR_WORKGITEMAIL>" ed25519 sign 2y
                    fpr="$(gpg --list-keys --with-colons "$RWR_WORKGITEMAIL" | awk -F: '/^fpr/ {print $10; exit}')"
                    [ -n "$fpr" ] || fail "could not read the new key's fingerprint"
                    echo "  fingerprint: $fpr"
                    echo "  share it:      gpg --armor --export $fpr"
                    echo "  later cleanup: gpg --edit-key $fpr  (uid N; deluid on old work UIDs)"
                    export RWR_WORKGITKEY="$fpr"
                    ;;
                e|E)
                    answer "fingerprint (40 hex chars) [] " ""
                    export RWR_WORKGITKEY="$ANSWER"
                    ;;
            esac
        fi

        # Work runs do not otherwise collect profiles. Basalt and the other AI
        # tools stay behind --profile ai.
        answer "profiles (comma list: ai; Enter for none) [] " ""
        PROFILES="$ANSWER"
        ;;
    *)
        # Personal trees gate machine-specific bits behind --profile.
        answer "profiles (comma list, Enter for none) [] " ""
        PROFILES="$ANSWER"
        ;;
esac

echo
echo "Ready. Collected for this run:"
env | grep '^RWR_' | sort | sed 's/^/  /'
if [ -n "${PROFILES:-}" ]; then echo "  profiles: $PROFILES"; fi
echo "  ssh-key passphrase: prompted by ssh-keygen during the run (not a variable)"
echo "  GPG passphrase:     prompted by pinentry, held by the agent"
echo

run_args=(all --init-file "$REPO_DIR/manifest.cue")
if [ -n "$config_name" ]; then
    run_args+=(--config-name "$config_name")
fi
if [ "${PROFILES:-}" != "" ]; then
    run_args+=(--profile "$PROFILES")
fi

if [ "${SETUP_DRY:-0}" = 1 ]; then
    echo "(SETUP_DRY=1) would exec: rwr ${run_args[*]}"
    exit 0
fi

if [ -n "$config_name" ]; then
    echo "Handing over to rwr for the $config_name tree:"
else
    echo "Handing over to rwr - pick the tree at the screen:"
fi
# Omarchy runs the theme-set hooks in the background unless the caller is a
# terminal or sets this. rwr checks each hook's result the moment
# `omarchy theme set` returns, so without it the first theme activation fails
# with "theme hook ... did not report successful execution".
export OMARCHY_THEME_WAIT=1

exec rwr "${run_args[@]}"
