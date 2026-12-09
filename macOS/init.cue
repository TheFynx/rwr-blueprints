{
	"blueprints": {
		"format": "cue",
		"git": {
			"target": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"url": "https://github.com/thefynx/rwr-blueprints.git"
		},
		"location": ".",

		// The default order runs scripts before configuration, which means the
		// com.apple.dock keys in configuration/defaults.cue are written *after*
		// scripts/dock.cue restarts the Dock - so on a fresh machine they only
		// take effect on the run after next. Swapping the two lands everything
		// in one pass.
		//
		// This list is exhaustive on purpose: rwr runs only the processors named
		// here, it does not fill in the ones left out, so an omission is a
		// silently skipped blueprint directory.
		//
		// ssh_keys and services are absent because this tree has no blueprint
		// for either: the only key is declared in bootstrap.cue, and rwr's
		// macOS services support can only launchctl-load a system
		// LaunchDaemon, which no package here registers - the ollama agent is
		// started from scripts/ollama.cue instead.
		"order": [
			"repositories",
			"packages",
			"users",
			"files",
			"fonts",
			"git",
			"configuration",
			"scripts",
		]
	},
	// No variables block: the account these blueprints shape is the invoking
	// user, and RWR_USERNAME overrides it. A "userDefined" default declared here
	// would never bind, because rwr lower-cases init-file variable keys.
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
}
