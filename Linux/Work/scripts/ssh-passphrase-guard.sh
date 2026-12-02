#!/bin/bash
# Fleet check: every SSH key on the office machine must have a passphrase.
# Read-only check of ~/.ssh; an empty-passphrase key fails the run loudly.
# The work key is generated with a passphrase by ssh_keys/work.cue (it relies
# on ssh-keygen's interactive prompt), and personal-style no_passphrase keys
# are what this guard keeps out.
set -euo pipefail

status=0
found=0

for f in "$HOME"/.ssh/*; do
    [ -f "$f" ] || continue
    case "$(basename "$f")" in
        *.pub|config|known_hosts*|authorized_keys|authorized_keys2|environment|*.bak|.gitignore) continue ;;
    esac
    # Only look at private-key files (rwr writes no public material beside them).
    grep -q "PRIVATE KEY" "$f" 2>/dev/null || continue

    found=$((found + 1))
    if ssh-keygen -y -P "" -f "$f" >/dev/null 2>&1; then
        echo "FAIL: $f has NO passphrase (an empty-passphrase read succeeded)." >&2
        status=1
    else
        echo "OK: $f is passphrase-protected."
    fi
done

if [ "$found" -eq 0 ]; then
    echo "OK: no SSH keys in ~/.ssh yet (first run happens before a key exists)."
fi

exit "$status"
