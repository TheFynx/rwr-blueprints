// Shared Linux data-drive setup. It remains opt-in via the data-drives
// profile because its UUIDs identify one workstation; the scripts safely skip
// absent disks even when a run is not profile-filtered.

// Two scripts keep a home-link conflict from preventing the mount step.
// `source` resolves from the importing tree's scripts/ directory, not from this
// file: rwr joins the walked blueprint file's dir with source + name, so every
// importer at Linux/<tree>/scripts/ reaches Common/scripts/ through ../../../.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "data-drives.sh",
			"profiles": ["data-drives"],
			"source": "../../../Common/scripts"
		},
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "home-links.sh",
			"profiles": ["data-drives"],
			"source": "../../../Common/scripts"
		}
	]
}
