// Work dotfiles. Sources resolve against THIS tree: "./src/" is work-owned,
// "../../../Common/..." is shared content referenced, not copied. Skipped
// from Common on purpose: .aliases, .functions, .exports, the fynx
// functions (no fynx build here), .bashrc, fish_variables (machine state),
// and Common's nvim lazy-lock (stock Omarchy nvim would get pinned to
// personal plugin versions by a stray lazy-lock).
{
	"templates": [
		// Personal identity by default (template with the shared variable set);
		// the work identity applies inside ~/git/arch/ via the includeIf block.
		// .gitconfig-work is a template too: rwr fills it from run-time
		// RWR_WORKGITNAME / RWR_WORKGITEMAIL / RWR_WORKGITKEY variables
		// (scripts/git-identity-guard.sh checks before anything deploys).
		{
			"action": "create",
			"name": ".gitconfig",
			"source": "./src/",
			"target": "{{ .User.home }}/",
			"variables": {
				"gitEmail": "levi@fynx.me",
				"gitName": "Levi Smith",
				"signingKey": "4B01A781536D3A8A05D65E63E5A290E73B0C6040"
			}
		},
		{
			"action": "copy",
			"name": ".gitconfig-work",
			"source": "./src/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": "config",
			"source": "./src/",
			"target": "{{ .User.home }}/.ssh/",
			"mode": "0600"
		},
		{
			"action": "create",
			"name": "config.fish",
			"source": "./src/",
			"target": "{{ .User.home }}/.config/fish/"
		},
		{
			"action": "create",
			"name": ".profile",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": ".gitignore",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": "starship.toml",
			"source": "../../../Common/fish/",
			"target": "{{ .User.home }}/.config/"
		},
		{
			"action": "copy",
			"names": ["ls.fish", "man.fish"],
			"source": "../../../Common/fish/functions/",
			"target": "{{ .User.home }}/.config/fish/functions/"
		}
	],
	"directories": [
		// Ghostty config from Common (work uses VS Code and Ghostty; skip the
		// alacritty and nvim portions of Common app-configs on purpose).
		{
			"action": "copy",
			"name": "ghostty",
			"source": "../../../Common/files/src/.config/ghostty",
			"target": "{{ .User.home }}/.config/ghostty"
		},
		// Desktop carry-over: Hyprland bindings/lua, launcher menu extension and
		// Topgrade config live once in the Omarchy tree (omarchy-src); the work
		// machine follows it rather than forking it.
		{
			"action": "copy",
			"name": "omarchy-desktop",
			"source": "../../Omarchy/files/omarchy-src/",
			"target": "{{ .User.home }}/"
		}
	]
}
