// Guard for the work git identity (see git-identity-guard.sh): the repo
// carries no work identity - name/email arrive as run-time RWR_* variables and
// the optional signing key enables signing. This entry runs in the scripts
// stage, ahead of the files processor, so a run missing the required values
// stops here with instructions instead of deploying an empty identity file.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"name": "git-identity-guard.sh",
			"source": "./"
		}
	]
}
