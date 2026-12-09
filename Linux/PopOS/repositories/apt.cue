{
	"repositories": [
		{
			"action": "add",
			"arch": "amd64",
			"channel": "stable",
			"component": "main",
			"key_url": "https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg",
			"name": "brave-browser",
			"package_manager": "apt",
			"url": "https://brave-browser-apt-release.s3.brave.com/"
		},
		{
			"action": "add",
			"arch": "amd64",
			// Pop!_OS tracks the noble base, so the jammy listing here only
			// produced uninstallable docker packages.
			"channel": "noble",
			"component": "stable",
			"key_url": "https://download.docker.com/linux/ubuntu/gpg",
			"name": "docker",
			"package_manager": "apt",
			"url": "https://download.docker.com/linux/ubuntu"
		},
		{
			"action": "add",
			"arch": "amd64",
			"channel": "stable",
			"component": "main",
			"key_url": "https://dl.google.com/linux/linux_signing_key.pub",
			"name": "google-chrome",
			"package_manager": "apt",
			// https: no reason to fetch a package list over plaintext when the
			// same host serves it encrypted.
			"url": "https://dl.google.com/linux/chrome/deb/"
		},
		{
			"action": "add",
			"arch": "amd64",
			"channel": "stable",
			"component": "main",
			"key_url": "https://packages.microsoft.com/keys/microsoft.asc",
			"name": "vscode",
			"package_manager": "apt",
			"url": "https://packages.microsoft.com/repos/code"
		},
		{
			"action": "add",
			"arch": "amd64",
			"channel": "/",
			"key_url": "https://dbeaver.io/debs/dbeaver.gpg.key",
			"name": "dbeaver",
			"package_manager": "apt",
			"url": "https://dbeaver.io/debs/dbeaver-ce"
		},
		{
			"action": "add",
			"arch": "amd64",
			// Same noble base as the docker listing; hashicorp publishes a
			// noble channel for it.
			"channel": "noble",
			"component": "main",
			"key_url": "https://apt.releases.hashicorp.com/gpg",
			"name": "hashicorp",
			"package_manager": "apt",
			"url": "https://apt.releases.hashicorp.com"
		},
		{
			"action": "add",
			"arch": "amd64",
			"channel": "stable",
			"component": "main",
			"key_url": "https://keybase.io/docs/server_security/code_signing_key.asc",
			"name": "keybase",
			"package_manager": "apt",
			"url": "https://prerelease.keybase.io/deb"
		},
		{
			"action": "add",
			"arch": "amd64",
			"channel": "cloud-sdk",
			"component": "main",
			"key_url": "https://packages.cloud.google.com/apt/doc/apt-key.gpg",
			"name": "gcloud",
			"package_manager": "apt",
			"url": "https://packages.cloud.google.com/apt"
		}
	]
}
