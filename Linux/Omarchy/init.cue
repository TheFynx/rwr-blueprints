// Omarchy tree: the opinionated Arch + Hyprland distro gets its own tree
// because it owns most of ~/.config itself. This tree overlays only what is
// ours (keybinds, pinned nvim) and imports the shared Arch package bases.
// Matched by distro: omarchy (ID=omarchy, ID_LIKE=arch).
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
		"order": ["ssh_keys", "packages", "scripts", "users", "files", "services", "git", "configuration"]
	},
	// The package files here carry yay targets (the shared Arch AUR bases), so
	// the helper has to be declared: this tree has no package file of its own
	// that could add it.
	"packageManagers": [
		{
			"action": "install",
			"name": "yay"
		}
	]
	// No variables block: the account shaped is the invoking user, and
	// RWR_USERNAME overrides it. A "userDefined" default declared here would
	// never bind, because rwr lower-cases init-file variable keys.
}
