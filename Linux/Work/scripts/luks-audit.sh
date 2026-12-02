#!/bin/bash
# Office requirement: full disk encryption, done at OS install. This is the
# read-only guard rwr runs on every pass: it fails the run loudly when the
# root filesystem is not on LUKS.
set -euo pipefail

src=$(findmnt -nro SOURCE /)
# A btrfs root prints as /dev/mapper/luks-...[/subvol]; drop the bracket part.
bare="${src%%\[*}"

if lsblk -s -o NAME,TYPE "$bare" 2>/dev/null | awk 'BEGIN{ok=0} $2=="crypt" {ok=1} END{exit ok ? 0 : 1}'; then
    echo "OK: / ($src) sits on LUKS."
else
    echo "FAIL: / ($src) is NOT on LUKS." >&2
    echo "      This machine holds work data; reinstall with full-disk encryption" >&2
    echo "      (choose 'use entire disk with encryption' in the Omarchy installer)" >&2
    exit 1
fi
