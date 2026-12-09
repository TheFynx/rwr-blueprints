// No dictation, every Linux tree: Voxtype is stopped, masked, uninstalled and
// its config deleted. Two entries because the work splits by privilege: the
// user pass masks the per-user unit and removes the config, the elevated pass
// removes the package and any system unit.
//
// `source` resolves from the importing tree's scripts/ directory, so every
// importer at Linux/<tree>/scripts/ reaches Common/scripts/ through ../../../.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"name": "no-dictation.sh",
			"source": "../../../Common/scripts"
		},
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "no-dictation.sh",
			"source": "../../../Common/scripts",
			"args": ["--system"]
		}
	]
}
