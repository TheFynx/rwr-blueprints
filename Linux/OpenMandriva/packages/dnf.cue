{
	"packages": [
		{
			"action": "install",
			"names": [
				"ca-certificates",
				"gnupg2",
				"openssl",
				"lib64openssl-devel",
				"make",
				"cmake",
				"lib64freetype6-devel",
				"lib64fontconfig-devel",
				"lib64xcb-devel",
				"lib64xkbcommon-devel",
				"gcc-c++",
				"graphviz",
				"git",
				"tree",
				"unzip",
				"unrar",
				"zip",
				"xclip",
				"rsync",
				"lm_sensors",
				"gzip",
				"p7zip",
				"bzip2",
				"python3-requests",
				"python3-pip",
				"pkgconfig",
				"vlc",
				"gimp",
				"pavucontrol",
				"playerctl",
				// No docker, docker-compose or keybase: their repos were Fedora
				// ones this distro cannot use, and OpenMandriva has no
				// replacement for them, so nothing here could install them.
				"brave-browser",
				"google-chrome-stable",
				"code",
				"steam",
				"bat",
				"eza",
				"bottom"
			],
			"package_manager": "dnf"
		}
	]
}
