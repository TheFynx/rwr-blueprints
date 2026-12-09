// Rename-migration purges (shelly -> shelly-bin, appimagelauncher ->
// appimagelauncher-beta-bin, protonup-qt -> protonup-qt-bin), the same shared
// script the Arch tree runs. This tree orders packages before scripts, unlike
// Arch, because its own scripts need the Go toolchain packages install (the
// fynx build). That is safe here: the names purged are the pre-rename packages,
// and the -bin replacements carry different names, so the install cannot
// collide with the purge.
{
	"scripts": [
		{
			"action": "run",
			"exec": "bash",
			"elevated": true,
			"name": "purge-defaults.sh",
			"source": "../../Arch/scripts/"
		}
	]
}
