// Read-only guard, every pass: / must sit on LUKS, or the run fails loudly.
// Failing here means reinstall, not a rwr change.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"name": "luks-audit.sh",
			"source": "./"
		}
	]
}
