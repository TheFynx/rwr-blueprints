// User shaping for the work machine (docker group, fish login shell).
//
// Self-contained rather than importing Common/users/users.cue, but the same
// target expression: the invoking account, with RWR_USERNAME overriding it.
// index is what makes the fallback safe - keys declared under an init file's
// "variables.userDefined" reach templates lowercased, so a USERNAME declared
// there never binds and a bare .UserDefined.USERNAME aborts the users stage.
//
// NOTE for future edits: rwr templates the raw file text before CUE parses it,
// so template actions must not contain a \" escape, and comments must not
// contain template syntax in braces - they are resolved too.
{
	"users": [
		{
			"action": "modify",
			"name": "{{ if index .UserDefined `USERNAME` }}{{ index .UserDefined `USERNAME` }}{{ else }}{{ .User.username }}{{ end }}",
			"add_groups": ["docker"]
		},
		{
			"action": "modify",
			"name": "{{ if index .UserDefined `USERNAME` }}{{ index .UserDefined `USERNAME` }}{{ else }}{{ .User.username }}{{ end }}",
			"new_shell": "/usr/bin/fish"
		}
	]
}
