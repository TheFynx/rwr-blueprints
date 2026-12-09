{
	"packages": [
		{
			"action": "install",
			"names": [
				"ca-certificates",
				"gnupg",
				"gpg",
				"openssl",
				"nala",
				"vlc",
				"coreutils",
				"playerctl",
				// No apt-transport-https: apt handles HTTPS itself since 1.5,
				// so the package is vestigial on noble.
				"build-essential",
				"graphviz",
				"git",
				"tree",
				"unzip",
				"unrar",
				"zip",
				"xclip",
				"rsync",
				"psensor",
				"gzip",
				// 7zip supersedes p7zip, which current releases no longer
				// carry.
				"7zip",
				"shfmt",
				"bzip2",
				"python3-requests",
				"python3-pip",
				"fonts-unifont",
				"gimp",
				"pavucontrol",
				"docker-ce",
				"docker-ce-cli",
				"docker-compose-plugin",
				"docker-buildx-plugin",
				"brave-browser",
				"dbeaver-ce",
				"google-chrome-stable",
				"code",
				"keybase",
				"cmake",
				"pkg-config",
				"libfreetype6-dev",
				"libfontconfig1-dev",
				"libxcb-xfixes0-dev",
				"libxkbcommon-dev",
				"google-cloud-cli",
				"steam"
			],
			"package_manager": "apt"
		}
	]
}
