// AUR protection: aurguard scans post-install from its signed pacman repo
// (user timers via `aurguard enable`); aur-sleuth audits pre-install as yay's
// default makepkg wrapper, backed by the LOCAL ollama. Two entries because
// they run at different privilege levels. Both are best-effort by design:
// network trouble or an aurguard hiccup must not abort the whole provision.
// Every failure is reported loudly at the end of the run by the scripts.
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
