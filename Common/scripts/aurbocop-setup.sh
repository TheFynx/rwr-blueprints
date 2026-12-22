#!/usr/bin/env bash
# Install and configure aurbocop (aurbo) on Arch-family machines.
#
# Legacy aurguard and aur-sleuth cleanup runs first through
# cleanup-legacy-aur.sh in the scripts blueprint.
#
# Modes:
#   build     clone/fetch the checkout and build ./aurbocop in the checkout
#   --system  install the binary, pacman hooks, and daily audit timer
#   finalize  route yay through aurbo-makepkg and enable user notifications
set -euo pipefail

mode="${1:-build}"
[[ $mode == --system ]] && mode=system

if [[ $mode == build || $mode == finalize ]]; then
	project="$HOME/git/thefynx/aurbocop"
fi

if [[ $mode == build ]]; then
	# Never let git or ssh stop to ask a question. rwr's screen hides the
	# prompt, so a passphrase-protected key that is not in the agent, or a
	# first-contact host key question, held the whole run for 30 minutes on the
	# work laptop. BatchMode makes ssh fail at once instead. The clone and fetch
	# messages below then say what to do. go build inherits these too, for any
	# private module it fetches through git.
	export GIT_TERMINAL_PROMPT=0
	export GIT_SSH_COMMAND="ssh -oBatchMode=yes -oConnectTimeout=15"

	if [[ ! -d "$project/.git" ]]; then
		mkdir -p "$(dirname "$project")"
		echo "aurbocop: cloning TheFynx/aurbocop"
		if ! git clone --quiet git@github.com:TheFynx/aurbocop.git "$project"; then
			echo "aurbocop: clone failed; check SSH access to TheFynx/aurbocop" >&2
			echo "aurbocop: load the key first (ssh-add) and confirm with: ssh -T git@github.com" >&2
			exit 1
		fi
	else
		# Bring an existing checkout up to origin/master, so the run installs
		# the current aurbocop and not whatever was last pulled by hand. Only a
		# fast-forward of a clean master is taken. Local work is left alone and
		# reported, and the build then uses the local state.
		if ! git -C "$project" fetch --quiet origin; then
			echo "aurbocop: fetch failed (key not in the agent?); building the local state" >&2
		fi
		behind=$(git -C "$project" rev-list --count HEAD..origin/master 2>/dev/null || echo 0)
		if [[ "$behind" != 0 ]]; then
			branch=$(git -C "$project" symbolic-ref --quiet --short HEAD || true)
			if [[ $branch == master && -z $(git -C "$project" status --porcelain --untracked-files=no) ]] &&
				git -C "$project" merge --quiet --ff-only origin/master; then
				echo "aurbocop: updated checkout by $behind commits"
			else
				echo "aurbocop: checkout is $behind commits behind origin/master and has local work - building local state" >&2
			fi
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

	(cd "$project" && "$go_bin" build -o "$project/aurbocop" ./cmd/aurbocop)
	echo "aurbocop: built $project/aurbocop"
elif [[ $mode == system ]]; then
	user="${SUDO_USER:-}"
	if [[ -z $user || $user == root ]]; then
		echo "aurbocop: cannot determine invoking user; run through rwr elevated" >&2
		exit 1
	fi
	target_home=$(getent passwd "$user" | cut -d: -f6)
	project="$target_home/git/thefynx/aurbocop"

	if [[ ! -x "$project/aurbocop" || ! -f "$project/contrib/install-system.sh" ]]; then
		echo "aurbocop: built binary or checkout missing for $target_home; run the build pass first" >&2
		exit 1
	fi

	# install-system.sh installs the binary built in the checkout and starts
	# the first audit synchronously; cap that wait so provisioning is not held
	# up by a full scan, then let it continue in the background. The audit runs
	# as the operator and reads their user config.
	#
	# AURBO_BIN_DIR points an older install-system.sh at the checkout build.
	# A checkout with local work is not updated, so it can lag behind the
	# current script. The older script looks in ~/.local/bin by default and fails
	# there, which leaves a stale gate in /usr/bin that blocks every install.
	# The current script ignores the variable.
	set +e
	AURBO_BIN_DIR="$project" timeout 15 bash "$project/contrib/install-system.sh"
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
	# Fallback config for machines that do not deploy a tree-specific file.
	# Work deploys its Claude Sonnet config in the files stage.
	config="$HOME/.config/aurbocop/config.toml"
	if [[ ! -f "$config" && ! -f "$HOME/.config/aurbocop/config.json" ]]; then
		install -d -m 0700 "$HOME/.config/aurbocop"
		cat >"$config" <<'EOF'
[scan]
warn_threshold = 2
new_package_days = 7
on_warning = "ask"

[notify]
level = "review"
enabled = true

[models]
mode = "off"
EOF
		chmod 0600 "$config"
	fi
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
