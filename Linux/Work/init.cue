// Work tree: the office Lenovo, an Omarchy machine. Same shape as
// Linux/Omarchy: this tree owns the work package set, the fleet guards and
// scripts, and imports the shared Omarchy desktop configuration and theme
// base. No credentials processor (the work GPG key is handled outside rwr,
// see README.md) and no installs for Fleet, 1Password, or Bitwarden.
//
// Run-time identity: RWR_* env vars land in .UserDefined with case kept
// (RWR_WORKGITNAME -> WORKGITNAME), and the users blueprint falls back to the
// invoking account (.User.username). No identity is stored in this repo.
{
	"blueprints": {
		"format": "cue",
		"git": {
			"target": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"url": "https://github.com/thefynx/rwr-blueprints.git"
		},
		"location": ".",
		"order": ["ssh_keys", "packages", "scripts", "users", "files", "services", "git", "configuration"]
	},
	// AUR targets below are yay packages, so the helper is declared here rather
	// than assumed to exist on the machine.
	"packageManagers": [
		{
			"action": "install",
			"name": "yay"
		}
	],
	"variables": {
		"userDefined": {}
	}
}

