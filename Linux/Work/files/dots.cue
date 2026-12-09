// Work dotfiles: the full personal Omarchy set, COPIED into this tree.
// Work-only deviations, in ./src/: .exports and config.fish carry no
// DOCKER_CONTENT_TRUST (fleet inventories docker usage), the ssh config names
// the work key, the ssh key and .ssh enrollment are not shared, and the git
// identity is the work identity outright (run-time variables, no personal
// defaults). No steam/wine fish functions; nvim stays stock (no lazy-lock).
{
	"templates": [
		// Work identity is the machine identity here: name/email (and the
		// optional signing key) come from RWR_WORKGITNAME / RWR_WORKGITEMAIL /
		// RWR_WORKGITKEY at run time; enforced by scripts/git-identity-guard.sh.
		{
			"action": "create",
			"name": ".gitconfig",
			"source": "./src/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": "config",
			"source": "./src/",
			"target": "{{ .User.home }}/.ssh/",
			"mode": "0600"
		},
		{
			"action": "create",
			"name": "config.fish",
			"source": "./src/",
			"target": "{{ .User.home }}/.config/fish/"
		},
		{
			"action": "create",
			"name": ".path",
			"source": "./src/dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": ".bashrc",
			"source": "./src/dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": ".profile",
			"source": "./src/dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": ".gitignore",
			"source": "./src/dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": ".aliases",
			"source": "./src/dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": ".exports",
			"source": "./src/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": ".functions",
			"source": "./src/dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": "starship.toml",
			"source": "./src/fish/",
			"target": "{{ .User.home }}/.config/"
		},
		{
			"action": "copy",
			"name": "fish_variables",
			"source": "./src/fish/",
			"target": "{{ .User.home }}/.config/fish/"
		},
		{
			"action": "copy",
			"name": "ufw-work",
			"source": "./src/.local/bin/",
			"target": "{{ .User.home }}/.local/bin/",
			"mode": "0755"
		},
		{
			"action": "copy",
			"names": [
				"copy_repo_contents.fish",
				"dclean.fish",
				"digga.fish",
				"dmm.fish",
				"fs.fish",
				"git-check.fish",
				"isup.fish",
				"ls.fish",
				"man.fish"
			],
			"source": "./src/fish/functions/",
			"target": "{{ .User.home }}/.config/fish/functions/"
		}
	],
	"directories": [
		{
			"action": "copy",
			"name": "ghostty",
			"source": "./src/app-src/.config/",
			"target": "{{ .User.home }}/.config/"
		},
		{
			"action": "copy",
			"name": ".config",
			"source": "./src/omarchy-src/",
			"target": "{{ .User.home }}/"
		}
	]
}
