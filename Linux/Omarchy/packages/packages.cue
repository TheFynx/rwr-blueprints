// Personal Omarchy workstation packages. Omarchy's repo has grown: brave-origin-bin,
// visual-studio-code-bin, claude-code, opencode, crush-bin, mise-bin and tldr
// come from pacman instead of AUR. The old Arch AUR list is not imported here.
// Removed AUR entries from the former personal set are gone.
{
	"packages": [
		{
			"import": "../../Arch/packages/1-pacman.cue"
		},
		{
			"import": "../../../Common/packages/arch/base-aur.cue"
		},
		{
			"import": "../../../Common/packages/arch/gaming.cue",
			"profiles": ["gaming"]
		},
		{
			"action": "install",
			"names": [
				"brave-origin-bin",
				"visual-studio-code-bin",
				"claude-code",
				"crush-bin",
				"mise-bin",
				"tldr"
			],
			"package_manager": "pacman"
		},
		{
			"action": "install",
			"names": [
				"uno-calculator-bin"
			],
			"package_manager": "yay"
		}
	]
}
