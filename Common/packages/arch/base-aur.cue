// The AUR base every Arch-family machine installs. ntfs-3g is not here: it
// lives in the official repositories, so base-pacman carries it.
{
	"packages": [
		{
			"action": "install",
			"names": [
				"powerline-go-bin",
				"goreleaser-bin",
				"dasel-bin",
				"visual-studio-code-bin",
				"brave-bin",
				"nodenv",
				"ttf-unifont",
				"funzzy",
				"topgrade"
			],
			"package_manager": "yay"
		}
	]
}
