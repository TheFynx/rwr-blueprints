// macOS counterpart to Arch/users/users.cue: fish as the login shell.
//
// Common/users/users.cue is deliberately not imported - it adds the `docker`
// group, which does not exist on macOS.
//
// brew's prefix is arch-dependent (Apple Silicon /opt/homebrew, Intel
// /usr/local), so the path is resolved at render time. The users processor sets
// the OpenDirectory UserShell attribute; scripts/shell.cue registers the same
// path in /etc/shells, which dscl does not touch.
{
	"users": [
		{
			"action": "modify",
			// The invoking account, the same expression Common/users/users.cue
			// uses: RWR_USERNAME wins when it is exported, and index keeps a
			// missing UserDefined key from aborting the whole stage.
			"name": "{{ if index .UserDefined `USERNAME` }}{{ index .UserDefined `USERNAME` }}{{ else }}{{ .User.username }}{{ end }}",
			// Backquotes, not \" - the Go template action is parsed before CUE
			// sees the file, and \" is not valid template syntax.
			"new_shell": "{{ if eq .System.osArch `arm64` }}/opt/homebrew/bin/fish{{ else }}/usr/local/bin/fish{{ end }}"
		}
	]
}
