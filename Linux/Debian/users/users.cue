// Shared user shaping (docker group) + fish login shell.
{
	"users": [
		{
			"import": "../../../Common/users/users.cue"
		},
		{
			"action": "modify",
			"name": "{{ if index .UserDefined `USERNAME` }}{{ index .UserDefined `USERNAME` }}{{ else }}{{ .User.username }}{{ end }}",
			"new_shell": "/usr/bin/fish"
		}
	]
}
