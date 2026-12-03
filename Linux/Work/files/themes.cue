// Theme assets, COPIED into this tree (theme-src). Same deployment entries the
// shared themes use; sources are local to this tree.
{
	"directories": [
		{
			"action": "copy",
			"name": ".config",
			"source": "./src/theme-src/home",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": ".local",
			"source": "./src/theme-src/home",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": "backgrounds",
			"source": "./src/theme-src/minecraft",
			"target": "{{ .User.home }}/.config/omarchy/themes/minecraft-deepstone/"
		},
		{
			"action": "copy",
			"name": "backgrounds",
			"source": "./src/theme-src/minecraft",
			"target": "{{ .User.home }}/.config/omarchy/themes/minecraft-nether/"
		},
		{
			"action": "copy",
			"name": "backgrounds",
			"source": "./src/theme-src/minecraft",
			"target": "{{ .User.home }}/.config/omarchy/themes/minecraft-end/"
		}
	]
}
