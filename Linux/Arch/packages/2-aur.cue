// Arch workstation AUR packages that remain on a plain Arch/PrismLinux tree.
// Omarchy's repo now supplies brave-origin-bin, visual-studio-code-bin, claude-code,
// crush-bin and opencode; Omarchy trees install those through pacman.
// Removed AUR entries: gosec, r8126-dkms, nsis, bambustudio-appimage,
// openaudible-bin, pince-git, protonup-qt-bin, pix, maplemono-ttf,
// needrestart, shelly-bin, appimagelauncher-beta-bin.
{
	"packages": [
		{
			"action": "install",
			"names": [
				"brave-origin-bin",
				"visual-studio-code-bin",
				"claude-code",
				"crush-bin",
				"uno-calculator-bin"
			],
			"package_manager": "yay"
		}
	]
}
