// The shared AUR base for Arch-family machines. Packages that are now in
// Omarchy's repo (brave-origin-bin, visual-studio-code-bin, claude-code,
// crush-bin) are installed through pacman on Omarchy trees. nvm comes from
// extra. gosec-bin avoids the AUR source-build issues seen with gosec;
// protontricks and the gaming tools live behind --profile gaming.
{
	"packages": [
		{
			"action": "install",
			"names": [
				"goreleaser-bin",
				"gosec-bin",
				"ttf-unifont",
				"topgrade",
				"spotify-soloist-bin"
			],
			"package_manager": "yay"
		}
	]
}
