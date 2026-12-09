{
	"blueprints": {
		"format": "cue",
		"git": {
			"target": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"url": "https://github.com/thefynx/rwr-blueprints.git"
		},
		// Exhaustive list: rwr runs only the processors named here. Vendor
		// repositories land before packages so dnf can resolve them. This tree has
		// no scripts and no configuration module.
		"location": ".",
		"order": ["repositories", "packages", "fonts", "users", "files", "services", "git"]
	},
	"packageManagers": [
		{
			"action": "install",
			"name": "brew"
		},
		{
			"action": "install",
			"name": "cargo"
		}
	]
	// The account the users blueprints shape is the invoking user, the one that
	// runs rwr; RWR_USERNAME overrides it. A "userDefined" default declared
	// here would never bind: rwr lowercases init-file variable keys, so the
	// users blueprint reads .User.username instead.
}
