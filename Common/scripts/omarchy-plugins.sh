#!/usr/bin/env bash
# Clone or update the shared omarchy-plugins checkout with the system git.
#
# This is a script and not a git blueprint on purpose. omarchy-plugins is a
# SHA-256 repository, and rwr's built-in git client (go-git v5) cannot clone
# one: it fails with "pkt-line 3: no space after hash". The clone then never
# lands, and the Omarchy configuration aborts on the first plugin path with
# "no such file or directory". The system git handles SHA-256 fine.
#
# HTTPS so a fresh machine clones before its SSH key exists on GitHub. An
# existing checkout keeps its own origin (the dev machine uses SSH).
set -euo pipefail

DIR="${HOME}/git/thefynx/omarchy-plugins"
URL="https://github.com/TheFynx/omarchy-plugins.git"

if [ ! -d "${DIR}/.git" ]; then
	if [ -e "$DIR" ] && [ -n "$(ls -A "$DIR" 2>/dev/null)" ]; then
		echo "omarchy-plugins: ${DIR} exists but is not a git checkout; move it aside" >&2
		exit 1
	fi
	mkdir -p "$(dirname "$DIR")"
	GIT_TERMINAL_PROMPT=0 git clone --quiet "$URL" "$DIR"
	echo "omarchy-plugins: cloned to ${DIR}"
else
	# Update only when it is safe. Local edits, a diverged branch, or no
	# network leave the checkout as it is: the plugins still install from it.
	if [ -n "$(git -C "$DIR" status --porcelain)" ]; then
		echo "omarchy-plugins: local changes present, not pulling"
	elif GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND="ssh -oBatchMode=yes" \
		git -C "$DIR" pull --quiet --ff-only; then
		echo "omarchy-plugins: up to date at $(git -C "$DIR" rev-parse --short HEAD)"
	else
		echo "omarchy-plugins: pull skipped (diverged, detached, or offline), using the existing checkout" >&2
	fi
fi

# The configuration processor reads plugins/<id> from here. Fail now with a
# clear message instead of letting it fail later on a bare path.
if [ ! -d "${DIR}/plugins" ]; then
	echo "omarchy-plugins: ${DIR}/plugins is missing after clone/update" >&2
	exit 1
fi
