// Red Pen: the writing skill and its linter, from github.com/TheFynx/red-pen.
//
// Two halves ship there and both are installed: SKILL.md plus references/ go to
// ~/.claude/skills/red-pen (the personal-scope location Claude Code, OpenCode
// and Crush read), and the linter is built from the same checkout into
// ~/.local/bin. Neither half is fatal: a machine without a Go toolchain still
// gets the skill, and a failed build leaves provisioning alone.
scripts: [{
	action: "run"
	exec:   "bash"
	name:   "install-red-pen"
	content: """
		set -euo pipefail
		project="$HOME/git/thefynx/red-pen"
		skill="$HOME/.claude/skills/red-pen"
		bindir="$HOME/.local/bin"

		if [[ ! -d "$project/.git" ]]; then
			# HTTPS, so a machine clones before its SSH key is on GitHub.
			git clone --quiet https://github.com/TheFynx/red-pen.git "$project"
		else
			git -C "$project" fetch --quiet origin 2>/dev/null || true
			behind=$(git -C "$project" rev-list --count master..origin/master 2>/dev/null || echo 0)
			if [[ "$behind" != "0" ]]; then
				echo "red-pen: checkout is $behind commits behind origin/master - installing the local state" >&2
			fi
		fi

		# A copy, not a symlink: Cursor does not follow symlinks, and one copy
		# serves Claude Code, OpenCode and Crush.
		if [[ -f "$project/SKILL.md" && -d "$project/references" ]]; then
			mkdir -p "$skill"
			install -m 0644 "$project/SKILL.md" "$skill/SKILL.md"
			rm -rf "$skill/references"
			cp -r "$project/references" "$skill/references"
			echo "red-pen: skill deployed to $skill"
		else
			echo "red-pen: $project has no SKILL.md or references/ - skill not deployed" >&2
		fi

		# Built from the checkout so the linter and the skill never disagree.
		if command -v go >/dev/null 2>&1; then
			mkdir -p "$bindir"
			if ( cd "$project" && GOBIN="$bindir" go install ./cmd/red-pen-lint ); then
				echo "red-pen: $("$bindir/red-pen-lint" -version 2>/dev/null || echo "$bindir/red-pen-lint")"
			else
				echo "red-pen: go install failed - linter missing, skill still usable" >&2
			fi
		else
			echo "red-pen: no Go toolchain - linter skipped, skill still usable" >&2
		fi
		"""
}]
