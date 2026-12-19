// Opt-in gaming stack, selected with --profile gaming. Steam and Wine helpers
// do not belong on a plain workstation or laptop run. Work excludes the profile.
{
	"packages": [
		{
			"action": "install",
			"profiles": ["gaming"],
			"names": [
				"steam",
				"protontricks",
				"gameconqueror"
			],
			"package_manager": "pacman"
		},
		{
			"action": "install",
			"profiles": ["gaming"],
			"names": [
				"protonup-qt-bin",
				"pince-git"
			],
			"package_manager": "yay"
		}
	]
}
