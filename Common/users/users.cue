// Shared user shaping, every Linux machine.
//
// The target is the invoking account, because rwr never provisions root's home
// and setup.sh re-execs as the sudo user. RWR_USERNAME still wins when it is
// exported, and index is what makes that safe: keys declared under an init
// file's "variables.userDefined" reach templates lowercased, so a USERNAME
// declared there never binds, and a bare .UserDefined.USERNAME aborts the whole
// users stage with "map has no entry for key". index yields the zero value
// instead, so the else branch supplies the fallback.
//
// The key is backquoted inside the template action: rwr templates the raw file
// text before CUE parses it, so a \" escape there is not valid template syntax.
{
	"users": [
		{
			"action": "modify",
			"add_groups": ["docker"],
			"name": "{{ if index .UserDefined `USERNAME` }}{{ index .UserDefined `USERNAME` }}{{ else }}{{ .User.username }}{{ end }}"
		}
	]
}
