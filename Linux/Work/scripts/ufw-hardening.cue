// Elevated: ufw needs root. Idempotent - first pass sets the policies and
// enables; later passes confirm only. services/services.cue handles the ufw
// unit after this stage.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "ufw-hardening.sh",
			"source": "./"
		}
	]
}
