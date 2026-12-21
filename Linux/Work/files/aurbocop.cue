// Work aurbocop config: two-stage model review with Claude Sonnet through the
// local claude command. Kept private to the account.
{
	"files": [
		{
			"action": "copy",
			"name": "config.toml",
			"source": "./src/aurbocop/",
			"target": "{{ .User.home }}/.config/aurbocop/",
			"mode": "0600"
		}
	]
}
