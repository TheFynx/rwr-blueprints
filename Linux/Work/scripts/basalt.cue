// Basalt build, opt-in via --profile ai. The build is unprivileged and
// idempotent: it pins the reviewed commit, refuses a dirty checkout, and
// re-runs the configure so a changed model list is picked up.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"name": "basalt-build.sh",
			"profiles": ["ai"],
			"source": "./"
		}
	]
}
