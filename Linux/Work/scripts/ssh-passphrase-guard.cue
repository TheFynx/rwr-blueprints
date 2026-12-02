// Read-only guard, every pass: no passphrase-free keys in ~/.ssh. Runs after
// the ssh_keys stage, so a first-run key is checked the same pass it was
// created. A hand-imported unencrypted key fails the run loudly.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"name": "ssh-passphrase-guard.sh",
			"source": "./"
		}
	]
}
