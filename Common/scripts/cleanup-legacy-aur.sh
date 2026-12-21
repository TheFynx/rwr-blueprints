#!/usr/bin/env bash
# Remove legacy aurguard and aur-sleuth pieces so aurbocop can own AUR safety.
# Best effort: every missing piece is skipped and a failure never aborts the
# provisioning run.
set -u

mode="${1:-user}"
[[ $mode == --system ]] && mode=system

if [[ $mode == system ]]; then
	# aurguard package and any system/user units it installed.
	if command -v pacman >/dev/null 2>&1 && pacman -Qq aurguard >/dev/null 2>&1; then
		pacman -Rns --noconfirm aurguard >/dev/null 2>&1 || true
		echo "cleanup: removed legacy aurguard package"
	fi
	rm -f /etc/systemd/system/aurguard* /etc/systemd/user/aurguard* 2>/dev/null || true

	# aurguard's pacman repository block.
	if [[ -f /etc/pacman.conf ]] && grep -q '^\[aurguard\]' /etc/pacman.conf; then
		if tmp=$(mktemp); then
			if awk '
				/^\[aurguard\]$/ { skip = 1; next }
				skip && /^\[/ { skip = 0 }
				skip { next }
				{ print }
			' /etc/pacman.conf >"$tmp"; then
				install -m 0644 "$tmp" /etc/pacman.conf || true
				echo "cleanup: removed legacy [aurguard] repo"
			fi
			rm -f "$tmp"
		fi
	fi

	# aurguard's signing key, if it was imported.
	if command -v pacman-key >/dev/null 2>&1 &&
		pacman-key --list-keys B3FAACFC12BC59A4AD81EDCD3748D960BF3FBA87 >/dev/null 2>&1; then
		pacman-key --delete B3FAACFC12BC59A4AD81EDCD3748D960BF3FBA87 >/dev/null 2>&1 || true
	fi
	systemctl daemon-reload >/dev/null 2>&1 || true
	exit 0
fi

# User pass: aur-sleuth checkout, wrapper, and config.
rm -rf "$HOME/git/aur-sleuth" 2>/dev/null || true
rm -f "$HOME/.local/bin/aur-sleuth" "$HOME/.local/bin/makepkg-with-sleuthing" \
	"$HOME/.config/aur-sleuth.conf" 2>/dev/null || true
# Old blueprint install placed aurbocop in ~/.local/bin; the package build now
# installs to /usr/bin. Drop the stale copy so it cannot shadow the new one.
rm -f "$HOME/.local/bin/aurbocop" "$HOME/.local/bin/aurbo" 2>/dev/null || true

# aurguard's per-user timers.
if command -v systemctl >/dev/null 2>&1; then
	while read -r unit _; do
		[[ -n $unit ]] || continue
		systemctl --user disable --now "$unit" >/dev/null 2>&1 || true
	done < <(systemctl --user list-unit-files 'aurguard*' --no-legend 2>/dev/null || true)
	systemctl --user daemon-reload >/dev/null 2>&1 || true
fi
rm -f "$HOME/.config/systemd/user/aurguard"* 2>/dev/null || true

# If yay still names the removed aur-sleuth wrapper, put it back on makepkg.
# The aurbocop finalize pass then switches it to aurbo-makepkg.
if [[ -f "$HOME/.config/yay/config.json" ]] &&
	grep -q 'makepkg-with-sleuthing' "$HOME/.config/yay/config.json" &&
	command -v yay >/dev/null 2>&1; then
	yay -Y --makepkg makepkg --save >/dev/null 2>&1 || true
fi
exit 0
