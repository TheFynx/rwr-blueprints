// Theme carry-over: the shared desktop theme set (Minecraft Deepstone et al.)
// installs its background/font/icon support packages. Reuses the Common theme
// package list rather than forking it; the corresponding file and configuration
// imports live in files/themes.cue and configuration/omarchy.cue.
{
	"packages": [
		{
			"import": "../../../Common/omarchy/themes/packages.cue"
		}
	]
}
