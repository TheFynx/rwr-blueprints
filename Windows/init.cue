{
	"blueprints": {
		"format": "cue",
		"git": {
			"target": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"url": "https://github.com/thefynx/rwr-blueprints.git"
		},
		"location": "."
	},
	// No user variables and no users blueprint: rwr has no Windows
	// implementation for the users processor, and every path here is created by
	// the invoking account. A "userDefined" key would also have to be lower
	// case to bind at all (viper lower-cases init-file keys), and nothing would
	// read it.
	"packageManagers": [
		{
			"action": "install",
			"name": "chocolatey"
		},
		{
			"action": "install",
			"name": "scoop"
		},
		{
			"action": "install",
			"name": "cargo"
		}
	]
}
