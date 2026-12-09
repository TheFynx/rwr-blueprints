// CUPS printer setup. Opt-in via the printer profile because it names a
// specific printer (an office MFC reached over the LAN) and its address.
// The script skips cleanly when the printer is not reachable, so a machine
// without it is unaffected even when a run names no profiles.
//
// `source` resolves from the importing tree's scripts/ directory: every importer
// sits at Linux/<tree>/scripts/, so ../../../ reaches Common/scripts/.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "printer.sh",
			"profiles": ["printer"],
			"source": "../../../Common/scripts"
		}
	]
}
