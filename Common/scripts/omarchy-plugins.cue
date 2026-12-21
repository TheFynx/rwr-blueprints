// Shared omarchy-plugins checkout, cloned with the system git. Shared by the
// Omarchy, Animation, and Work trees, whose Omarchy configuration installs
// plugins from ~/git/thefynx/omarchy-plugins/plugins/<id>.
//
// It is a script because rwr's git processor cannot clone this repository:
// it is SHA-256 and go-git v5 rejects it. Scripts run before configuration in
// all three trees, so the checkout exists when the plugins are staged.
//
// `source` resolves from the importing tree's scripts/ directory, not from
// this file (rwr joins blueprintDir + source + name). Every importer lives at
// Linux/<tree>/scripts/, so this reaches Common/scripts/ from each one.
{
	"scripts": [
		{
			"action": "run"
			"exec": "bash"
			"name": "omarchy-plugins.sh"
			"source": "../../../Common/scripts"
		}
	]
}
