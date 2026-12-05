// Unraid workspace over Tailscale. Opt-in via the workspace profile: the
// host and share are this household's, and a machine that is not on the
// tailnet should not get a mount it cannot use.
//
// Two scripts keep a ~/workspace conflict from preventing the mount step,
// the same split data-drives and home-links use.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "workspace.sh",
			"profiles": ["workspace"],
			"source": "./"
		},
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "workspace-links.sh",
			"profiles": ["workspace"],
			"source": "./"
		}
	]
}
