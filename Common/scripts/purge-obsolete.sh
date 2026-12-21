#!/usr/bin/env bash
# Remove packages dropped from the personal and Omarchy setup. Skip absent
# targets: pacman -R fails on missing packages, which breaks convergence.
set -euo pipefail

for pkg in brave-bin yaru-icon-theme; do
	if pacman -Qq "$pkg" >/dev/null 2>&1; then
		if pacman -Rns --noconfirm "$pkg"; then
			echo "purged: $pkg"
		else
			echo "could not purge $pkg (something installed depends on it?)" >&2
		fi
	fi
done

echo "obsolete package purge complete"
