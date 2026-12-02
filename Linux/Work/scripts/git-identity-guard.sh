#!/bin/bash
# The repo stores no work identity; it is passed at run time. Runs before the
# files stage, so a run missing required values stops here instead of
# deploying a half-filled file:
#   RWR_WORKGITNAME, RWR_WORKGITEMAIL  required
#   RWR_WORKGITKEY                     optional (enables work-dir signing)
# rwr also exports resolved vars as RWR_VAR_<KEY>; both spellings accepted.
set -euo pipefail

name="${RWR_VAR_WORKGITNAME:-${RWR_WORKGITNAME:-}}"
email="${RWR_VAR_WORKGITEMAIL:-${RWR_WORKGITEMAIL:-}}"
key="${RWR_VAR_WORKGITKEY:-${RWR_WORKGITKEY:-}}"

if [ -z "$name" ] || [ -z "$email" ]; then
    echo "FAIL: the work git identity was not passed to this run." >&2
    echo "      This repo carries no work identity; fill the blanks at run time:" >&2
    echo "" >&2
    echo "        RWR_WORKGITNAME='Levi Smith' RWR_WORKGITEMAIL='you@work' \\" >&2
    echo "        rwr all --init-file ./manifest.cue --config-name work" >&2
    echo "" >&2
    echo "      Optional: RWR_WORKGITKEY=<40-char hex fingerprint> enables" >&2
    echo "      commit signing in work directories once the work GPG key exists." >&2
    exit 1
fi

if [ -n "$key" ]; then
    if ! printf '%s' "$key" | grep -qE '^[0-9a-fA-F]{40}$'; then
        echo "FAIL: RWR_WORKGITKEY must be a bare 40-hex-char GPG fingerprint" >&2
        echo "      (no spaces, no 0x prefix). Got: $key" >&2
        exit 1
    fi
    echo "OK: work identity '$name <$email>' with signing key ${key:0:16}..."
else
    echo "OK: work identity '$name <$email>', signing OFF (no work GPG key passed yet)."
fi
