#!/usr/bin/env bash
# Install and configure aurbocop (aurbo) on Arch-family machines.
#
# Legacy aurguard and aur-sleuth cleanup runs first through
# cleanup-legacy-aur.sh in the scripts blueprint.
#
# Modes:
#   build     clone/fetch the checkout, build the binary, and write the user
#             config when absent
#   --system  install the system hooks and timer
#   finalize  route yay through aurbo-makepkg and enable user notifications
set -euo pipefail

mode="${1:-build}"
[[ $mode == --system ]] && mode=system

if [[ $mode == build || $mode == finalize ]]; then
	project="$HOME/git/thefynx/aurbocop"
	bin_dir="$HOME/.local/bin"
fi

if [[ $mode == build ]]; then
	if [[ ! -d "$project/.git" ]]; then
		mkdir -p "$(dirname "$project")"
		echo "aurbocop: cloning TheFynx/aurbocop"
		if ! git clone --quiet git@github.com:TheFynx/aurbocop.git "$project"; then
			echo "aurbocop: clone failed; check SSH access to TheFynx/aurbocop" >&2
			exit 1
		fi
	else
		# Existing checkouts belong to their user: never mutate them.
		git -C "$project" fetch --quiet origin 2>/dev/null || true
		behind=$(git -C "$project" rev-list --count master..origin/master 2>/dev/null || echo 0)
		if [[ "$behind" != 0 ]]; then
			echo "aurbocop: checkout is $behind commits behind origin/master - building local state" >&2
		fi
	fi

	go_bin=$(command -v go || true)
	if [[ -x /usr/bin/go ]]; then
		go_bin=/usr/bin/go
	fi
	if [[ -z $go_bin ]]; then
		echo "aurbocop: missing Go toolchain" >&2
		exit 1
	fi

	mkdir -p "$bin_dir"
	(cd "$project" && "$go_bin" build -o "$bin_dir/aurbocop" ./cmd/aurbocop)
	ln -sfn aurbocop "$bin_dir/aurbo"
	echo "aurbocop: built $bin_dir/aurbocop"

	if [[ ! -f "$HOME/.config/aurbocop/config.toml" && ! -f "$HOME/.config/aurbocop/config.json" ]]; then
		"$bin_dir/aurbocop" setup --yes --model-review off --on-warning ask --new-package-days 7 \
			--warn-threshold 2 --notify-level review
	fi
elif [[ $mode == system ]]; then
	user="${SUDO_USER:-}"
	if [[ -z $user || $user == root ]]; then
		echo "aurbocop: cannot determine invoking user; run through rwr elevated" >&2
		exit 1
	fi
	target_home=$(getent passwd "$user" | cut -d: -f6)
	project="$target_home/git/thefynx/aurbocop"
	bin_dir="$target_home/.local/bin"

	if [[ ! -x "$bin_dir/aurbocop" || ! -f "$project/contrib/install-system.sh" ]]; then
		echo "aurbocop: built binary or checkout missing for $target_home; run the build pass first" >&2
		exit 1
	fi

	# install-system.sh runs the first audit synchronously; cap that wait so
	# provisioning is not held up by a full scan, then let it continue in the
	# background. The audit runs as the operator and reads their user config.
	export AURBO_BIN_DIR="$bin_dir"
	set +e
	timeout 15 bash "$project/contrib/install-system.sh"
	rc=$?
	set -e
	if [[ $rc -ne 0 && $rc -ne 124 ]]; then
		echo "aurbocop: system install failed (exit $rc)" >&2
		exit "$rc"
	fi
	if [[ ! -x /usr/bin/aurbocop || ! -f /etc/systemd/system/aurbocop-scan.timer ]]; then
		echo "aurbocop: system install incomplete" >&2
		exit 1
	fi
	systemctl daemon-reload
	systemctl enable --now aurbocop-scan.timer >/dev/null 2>&1 || true
	if [[ $rc -eq 124 ]]; then
		systemctl reset-failed aurbocop-scan.service >/dev/null 2>&1 || true
		systemctl start --no-block aurbocop-scan.service >/dev/null 2>&1 || true
	fi
	echo "aurbocop: system gate and daily audit installed"
elif [[ $mode == finalize ]]; then
	if command -v yay >/dev/null 2>&1; then
		if yay -Y --makepkg aurbo-makepkg --save >/dev/null 2>&1; then
			echo "aurbocop: yay now uses aurbo-makepkg"
		else
			echo "aurbocop: could not configure yay makepkg wrapper" >&2
		fi
	fi
	if command -v systemctl >/dev/null 2>&1; then
		if systemctl --user enable --now aurbocop-notify.path aurbocop-notify.timer >/dev/null 2>&1; then
			echo "aurbocop: user notifications enabled"
		else
			echo "aurbocop: could not enable user notifications (no user bus?)" >&2
		fi
	fi
else
	echo "usage: $0 [build|--system|finalize]" >&2
	exit 2
fi
