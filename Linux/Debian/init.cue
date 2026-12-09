// Debian/Ubuntu tree: standard setup translated to apt. Shared content lives
// in Common (packages/debian, scripts/debian, files) - this tree is a thin
// selector. Matched by distro ID (debian / ubuntu).
//
// Linux/Ubuntu duplicates this tree on purpose: the distro split lives in
// manifest.cue (distro: debian vs ubuntu) and the payload is otherwise
// identical. A change here belongs there too.
{
	"blueprints": {
		"format": "cue",
		except: ["credentials"],
		"git": {
			"target": "{{ .User.home }}/git/thefynx/rwr-blueprints",
			"url": "https://github.com/thefynx/rwr-blueprints.git"
		},
		"location": ".",
		"includes": ["../../Common/credentials/gpg.cue"],
		"order": ["packages", "users", "scripts", "files", "services", "git"]
	}
	// The account the users blueprints shape is the invoking user, the one that
	// runs rwr; RWR_USERNAME overrides it. A "userDefined" default declared
	// here would never bind: rwr lowercases init-file variable keys, so the
	// users blueprint reads .User.username instead.
}
