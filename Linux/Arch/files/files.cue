// Shared app configs come from Common/files/app-configs.cue. The same file is
// imported into "files" for its stale-~/.local/bin cleanup entries: rwr routes
// each imported file's sections to the matching processor.
{
	"directories": [
		{
			"import": "../../../Common/files/app-configs.cue"
		}
	],
	"files": [
		{
			"import": "../../../Common/files/app-configs.cue"
		}
	]
}
