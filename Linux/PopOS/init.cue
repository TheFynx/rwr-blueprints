{
	"blueprints": {
		"format": "cue",
		"git": {
			"target": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"url": "https://github.com/thefynx/rwr-blueprints.git"
		},
		// Exhaustive list: rwr runs only the processors named here. Vendor
		// repositories land before packages so apt can resolve them, and the
		// desktop configuration runs last so it applies to an installed system.
		// There is no scripts module in this tree.
		"location": ".",
		"order": ["repositories", "packages", "fonts", "users", "files", "services", "git", "configuration"]
	},
	// brew and cargo are the only managers anything here installs through;
	// the GNOME extensions this tree wants are switched on by
	// configuration/gsettings.cue, not installed by a package manager.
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
