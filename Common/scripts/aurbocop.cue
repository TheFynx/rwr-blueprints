// AUR safety with aurbocop on every Arch-family tree. Legacy aurguard and
// aur-sleuth pieces are cleaned first. The build pass clones and builds the
// local checkout and writes the user config; the elevated pass installs the
// pacman gate and daily audit; the finalize pass routes yay through
// aurbo-makepkg and enables user notifications.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"name": "cleanup-legacy-aur.sh",
			"source": "../../../Common/scripts"
		},
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "cleanup-legacy-aur.sh",
			"source": "../../../Common/scripts",
			"args": ["--system"]
		},
		{
			"action": "run",
			"exec": "bash",
			"name": "aurbocop-setup.sh",
			"source": "../../../Common/scripts"
		},
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "aurbocop-setup.sh",
			"source": "../../../Common/scripts",
			"args": ["--system"]
		},
		{
			"action": "run",
			"exec": "bash",
			"name": "aurbocop-setup.sh",
			"source": "../../../Common/scripts",
			"args": ["finalize"]
		}
	]
}
