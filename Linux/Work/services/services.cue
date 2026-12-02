// Services for the work machine: docker on (work containers), ufw on (the
// firewall script in scripts/ sets policy and runs `ufw --force enable`
// BEFORE these units get enabled/started). fwupd needs no unit changes; its
// refresh timers ship enabled with the package.
{
	"services": [
		{
			"action": "enable",
			"elevated": true,
			"name": "docker"
		},
		{
			"action": "start",
			"elevated": true,
			"name": "docker"
		},
		{
			"action": "enable",
			"elevated": true,
			"name": "ufw"
		},
		{
			"action": "start",
			"elevated": true,
			"name": "ufw"
		}
	]
}
