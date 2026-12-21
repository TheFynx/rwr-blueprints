// The shared Omarchy plugin checkout is required by the theme and plugin
// configuration (levi.menu, the theme picker, security center, Spotify).
// Work does not clone the personal rwr repos; see README.md.
{
	"git": [
		{
			"action": "clone",
			"name": "omarchy-plugins",
			"path": "{{ .User.home }}/git/thefynx/omarchy-plugins",
			"private": false,
			"url": "https://github.com/TheFynx/omarchy-plugins.git"
		}
	]
}
