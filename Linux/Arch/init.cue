{
	"blueprints": {
		"format": "cue",
		except: ["credentials"],
		"git": {
			"target": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"url": "https://github.com/thefynx/rwr-blueprints.git"
		},
		"location": ".",
		"includes": ["../../Common/credentials/gpg.cue"],
		// Exhaustive list of processors to run, in this order: rwr runs only
		// the processors named here and skips the rest silently. Scripts run
		// first so the rename-migration purges land before package installs.
		// Package files carry numeric prefixes (1-pacman.cue, 2-aur.cue) so
		// walk order keeps repo packages ahead of AUR builds.
		"order": ["scripts", "packages", "users", "files", "services", "git"]
	},
	"packageManagers": [
		{
			"action": "install",
			"name": "yay"
		}
	],
	// The account the users blueprints shape is the invoking user, the one that
	// runs rwr; RWR_USERNAME overrides it. A "userDefined" default declared
	// here would never bind: rwr lowercases init-file variable keys, so the
	// users blueprint reads .User.username instead.
}
