// Work AUR packages, kept to the minimum the approval email names. Full
// provenance and PKGBUILD evaluation table: README.md ("AUR provenance").
// All five were read end-to-end on 2026-12-01: pinned sha256 sources, no
// pipe-to-shell, no unexpected hooks, active maintenance.
{
	"packages": [
		{
			"action": "install",
			"names": [
				// Official: Brave's own release account. Release zips from
				// brave/brave-browser with pinned checksums. Not brave-bin,
				// per the email.
				"brave-origin-bin",
				// Community, canonical: maintained by dcelasun since Dec 2017,
				// .deb pulled from Microsoft's update server, pinned sha256s.
				"visual-studio-code-bin",
				// Official (upstream CI): thdxr holds the entry; the recipe is
				// anomalyco's generated template over their release assets.
				// The email's `opencode` name was renamed upstream.
				"opencode-bin",
				// Official: GoReleaser-generated, Charm staff maintainers
				// (@charm.sh). Release tarballs with pinned sha256s.
				"crush-bin"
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
				// surface. aur-sleuth audits it at install; aurguard rescans
				// daily. llama.cpp-vulkan-git is the drop-in swap.
				"llama.cpp-cuda-git"
			],
			"package_manager": "yay"
		}
	]
}
