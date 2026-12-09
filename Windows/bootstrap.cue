{
	// No owner or group: rwr applies directory attributes through chown and
	// os/user, and neither is usable on Windows (os/user returns a SID, which
	// fails to parse as a uid, and os.Chown is unsupported). The directories
	// are created by the invoking account, which already owns them.
	"directories": [
		{
			"action": "create",
			"name": "{{ .User.home }}/git/thefynx"
		},
		{
			"action": "create",
			"name": "{{ .User.home }}/git/public"
		},
		{
			"action": "create",
			"name": "{{ .User.home }}/git/fynxlabs"
		},
		{
			"action": "create",
			"name": "{{ .User.home }}/.ssh"
		}
	],
	"packages": [
		// The tooling git and the shell need before anything else runs. An
		// explicit package_manager is required here: a package with none falls
		// back to rwr's per-OS default, which on Windows is winget
		// (internal/system/windows.go prefers winget, chocolatey, scoop) - a
		// manager this tree never installs. chocolatey is the one init.cue
		// registers, and packages/chocolatey.cue already carries these names.
		{
			"action": "install",
			"names": [
				"git",
				"vim",
				"wget",
				"curl"
			],
			"package_manager": "chocolatey"
		}
	],
	"ssh_keys": [
		{
			"comment": "levi@fynx.me",
			"copy_to_github": true,
			"name": "git",
			"no_passphrase": true,
			"path": "{{ .User.home }}/.ssh/",
			"type": "ed25519"
		}
	]
}
