// Shared Linux Unraid workspace profile. Select --profile workspace on the
// work laptop; off the tailnet the mount stays on demand and ~/workspace is
// not linked until the share is reachable.
{
	"scripts": [
		{
			"import": "../../../Common/scripts/workspace.cue"
		}
	]
}
