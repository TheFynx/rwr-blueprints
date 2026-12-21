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
		}
		// omarchy-plugins is not here: it is a SHA-256 repository and rwr's git
		// client (go-git v5) cannot clone it. The Omarchy-desktop trees clone it
		// with the system git through Common/scripts/omarchy-plugins.sh instead.
		// nvim/AstroNvim moved out of here: the unpinned rolling clone broke too
		// often. The Arch-family trees pin it to a template commit via
		// Common/scripts/nvim.sh instead.
	]
}
