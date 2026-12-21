// Obsolete Arch-family packages: brave-bin is replaced by brave-origin-bin,
// and Omarchy dropped yaru-icon-theme. Shared implementation in
// Common/scripts/purge-obsolete.sh.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "purge-obsolete.sh",
			"source": "../../../Common/scripts"
		}
	]
}
