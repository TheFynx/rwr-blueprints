#!/usr/bin/env bash
# No dictation on any machine. Voxtype is removed, not only stopped, because
# the user does not use dictation and does not want it using resources. Every
# step skips what is already absent, so re-running is free.
#
# Two passes: the user pass masks the per-user unit and deletes its config, the
# elevated pass (--system) removes the package and any system unit. The package
# goes in the system pass because pacman needs root, and its post-remove hook
# is what tears down a unit the package installed.
set -euo pipefail

mode="${1:-user}"

remove_path() {
	[[ -e "$1" ]] || return 0
	rm -rf "$1"
	echo "removed $1"
}

if [[ $mode == "--system" || $mode == system ]]; then
	for pkg in voxtype voxtype-bin voxtype-git; do
		if pacman -Qq "$pkg" >/dev/null 2>&1; then
			if pacman -Rns --noconfirm "$pkg" >/dev/null 2>&1; then
				echo "removed package $pkg"
			else
				echo "could not remove $pkg (something depends on it?)" >&2
			fi
		fi
	done

	# A system-wide unit, if the package ever shipped one.
	if systemctl list-unit-files 'voxtype*' --no-legend 2>/dev/null | grep -q .; then
		systemctl disable --now voxtype.service >/dev/null 2>&1 || true
	fi
	remove_path /etc/systemd/system/voxtype.service
	systemctl mask voxtype.service >/dev/null 2>&1 || true
	remove_path /etc/voxtype

	echo "no-dictation: system pass done"
	exit 0
fi

# The dictation daemon runs as a per-user unit. Stop and disable whatever is
# running first, then drop a unit file the package installed, and only then
# mask the name: the mask is what keeps a later package install from starting
# it again, so it has to be the last thing left in place.
unit="$HOME/.config/systemd/user/voxtype.service"
if [ -f "$unit" ] && [ ! -L "$unit" ]; then
	rm -f "$unit"
	echo "removed $unit"
fi

if systemctl --user list-unit-files 'voxtype*' --no-legend 2>/dev/null | grep -q .; then
	while read -r name _; do
		[[ -n $name ]] || continue
		systemctl --user disable --now "$name" >/dev/null 2>&1 || true
	done < <(systemctl --user list-unit-files 'voxtype*' --no-legend 2>/dev/null || true)
fi

if systemctl --user mask voxtype.service >/dev/null 2>&1; then
	echo "masked voxtype.service"
else
	echo "no-dictation: could not mask voxtype.service (no user bus?)" >&2
fi
remove_path "$HOME/.config/voxtype"
remove_path "$HOME/.config/voxtype/config.toml"
remove_path "$HOME/.local/share/voxtype"
remove_path "$HOME/.local/state/voxtype"
remove_path "$HOME/.cache/voxtype"

echo "no-dictation: user pass done"
