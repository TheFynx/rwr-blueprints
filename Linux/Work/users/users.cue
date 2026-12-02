// User shaping for the work machine (docker group, fish login shell).
// Deliberately self-contained rather than importing Common/users/users.cue:
// that file references the UserDefined USERNAME strictly, which only works
// when RWR_USERNAME is exported (init-file userDeclared keys reach templates
// lowercased through viper, so its default never fires). rwr runs as the
// workstation's own user, so the invoking account (.User.username) is the
// right target unconditionally - no variable plumbing needed. NOTE for future
// edits: comments must not contain template syntax in braces - rwr resolves
// templates over the raw file text, comments included.
{
	"users": [
		{
			"action": "modify",
			"name": "{{ .User.username }}",
			"add_groups": ["docker"]
		},
		{
			"action": "modify",
			"name": "{{ .User.username }}",
			"new_shell": "/usr/bin/fish"
		}
	]
}
