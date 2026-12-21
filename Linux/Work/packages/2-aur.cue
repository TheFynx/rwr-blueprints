// Work AUR packages, kept to the minimum still outside Omarchy's repo.
// brave-origin-bin, visual-studio-code-bin, opencode (v2) and crush-bin moved
// to the Omarchy repo and are installed as pacman packages in 1-pacman.cue.
// Reviewed 2026-12-18: spotify-soloist-bin pulls the official Spotify CDN tarball;
// tfenv is the AUR Terraform version manager.
{
	"packages": [
		{
			"action": "install",
			"names": [
				// Official Spotify Soloist build from Spotify's CDN. Requires a
				// personal Soloist API key and one Connect pairing before it
				// plays locally. See README.md.
				"spotify-soloist-bin",
				"tfenv"
			],
			"package_manager": "yay"
		},
		{
			"action": "install",
			"profiles": ["ai"],
			"names": [
				// Community: Bink, since Jan 2026. No plain llama.cpp exists
				// anywhere; -git anchors the build to the official
				// ggml-org/llama.cpp repo, so the PKGBUILD is the review
				// surface. aurbocop scans the build before makepkg and audits
				// installed packages daily. llama.cpp-vulkan-git is the drop-in
				// swap.
				"llama.cpp-cuda-git"
			],
			"package_manager": "yay"
		}
	]
}
