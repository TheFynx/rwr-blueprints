// Keep the Omarchy dock off. Shared by the Omarchy, Animation, and Work trees
// so a fresh machine and an already-used desktop converge to the same
// preference. RWR's omarchy configuration schema does not expose dock settings
// yet, so this script writes shell.json directly (the same convergence
// laptop-idle.sh uses for shell timings).
//
// `source` resolves from the importing tree's scripts/ directory, not from
// this file (rwr joins blueprintDir + source + name). Every importer lives at
// Linux/<tree>/scripts/, so this reaches Common/scripts/ from each one.
{
	"scripts": [
		{
			"action": "run"
			"exec": "bash"
			"name": "omarchy-dock.sh"
			"source": "../../../Common/scripts"
		}
	]
}
