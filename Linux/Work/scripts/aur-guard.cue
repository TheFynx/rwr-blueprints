// AUR protection: aurguard scans post-install from its signed pacman repo
// (user timers via `aurguard enable`); aur-sleuth audits pre-install as yay's
// default makepkg wrapper, backed by the LOCAL ollama. Two entries because
// they run at different privilege levels. Both idempotent.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "aurguard-setup.sh",
			"source": "./"
		},
		{
			"action": "run",
			"exec": "bash",
			"name": "aur-sleuth-setup.sh",
			"source": "./"
		}
	]
}
