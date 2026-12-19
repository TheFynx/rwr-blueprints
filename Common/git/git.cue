// Shared checkouts, every machine. HTTPS so a fresh machine clones before
// its SSH key exists on GitHub.
{
	"git": [
		{
			"action": "clone",
			"name": "rwr",
			"path": "{{ .User.home }}/git/fynxlabs/rwr",
			"private": false,
			"url": "https://github.com/FynxLabs/rwr.git"
		},
		{
			"action": "clone",
			"name": "rwr-blueprints",
			"path": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"private": false,
			"url": "https://github.com/TheFynx/rwr-blueprints.git"
		},
		{
			"action": "clone",
			"name": "omarchy-plugins",
			"path": "{{ .User.home }}/git/thefynx/omarchy-plugins",
			"private": false,
			"url": "https://github.com/TheFynx/omarchy-plugins.git"
		}
		// nvim/AstroNvim moved out of here: the unpinned rolling clone broke too
		// often. The Arch-family trees pin it to a template commit via
		// Common/scripts/nvim.sh instead.
	]
}
