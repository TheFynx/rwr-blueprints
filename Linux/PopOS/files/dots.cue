{
	"templates": [
		{
			"action": "create",
			"name": ".path",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": ".bashrc",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": ".profile",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": ".gitconfig",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/",
			"variables": {
				"gitEmail": "levi@fynx.me",
				"gitName": "Levi Smith",
				// The current signing key: the retired 8BF6E007...4F8767
				// fingerprint no longer matches Common/credentials/gpg.cue.
				"signingKey": "4B01A781536D3A8A05D65E63E5A290E73B0C6040"
			}
		},
		// No elevated here: this lands in the user's own
		// ~/.local/share/applications, so root would leave a file the
		// desktop's user cannot update.
		{
			"action": "create",
			"name": "Alacritty.desktop",
			"source": "./src/desktop/",
			"target": "{{ .User.home }}/.local/share/applications/"
		},
		{
			"action": "create",
			"name": "config",
			"source": "../../../Common/ssh/",
			"target": "{{ .User.home }}/.ssh/"
		}
	]
}
