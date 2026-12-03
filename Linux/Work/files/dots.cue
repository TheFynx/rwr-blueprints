// Authoritative work dotfile deployment: the full personal Omarchy set,
// straight from Common. Sources resolve against THIS tree, so "./src/" is
// Work-owned and "../../../Common/..." is shared content referenced, not
// copied.
//
// Three deliberate deviations from the personal set:
//   - Gaming fish helpers (_steamapps, steamid, winedpi, winerun) do not
//     deploy; steam is not installed.
//   - .exports and config.fish are Work copies of the Common files with the
//     DOCKER_CONTENT_TRUST=0 line removed (fleet inventories docker usage).
//   - The ssh config names the WORK key (~/.ssh/work), no personal GitHub
//     enrollment. nvim stays stock: Common's lazy-lock is not deployed.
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
			"action": "copy",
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
			"name": ".aliases",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/"
		},
		// Work copy of the Common .exports with DOCKER_CONTENT_TRUST=0 removed.
		{
			"action": "copy",
			"name": ".exports",
			"source": "./src/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "copy",
			"name": ".functions",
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
			"name": "fish_variables",
			"source": "../../../Common/fish/",
			"target": "{{ .User.home }}/.config/fish/"
		},
		{
			"action": "copy",
			"names": [
				"copy_repo_contents.fish",
				"dclean.fish",
				"digga.fish",
				"dmm.fish",
				"fs.fish",
				"git-check.fish",
				"isup.fish",
				"ls.fish",
				"man.fish"
			],
			"source": "../../../Common/fish/functions/",
			"target": "{{ .User.home }}/.config/fish/functions/"
		}
	],
	"directories": [
		// Terminal configs straight from Common app-configs.
		{
			"action": "copy",
			"name": "ghostty",
			"source": "../../../Common/files/src/.config/ghostty",
			"target": "{{ .User.home }}/.config/ghostty"
		},
		{
			"action": "copy",
			"name": "alacritty",
			"source": "../../../Common/files/src/.config/alacritty",
			"target": "{{ .User.home }}/.config/alacritty"
		},
		// Desktop carry-over: Hyprland bindings/lua, launcher menu extension
		// and Topgrade config live once in the Omarchy tree (omarchy-src).
		{
			"action": "copy",
			"name": "omarchy-desktop",
			"source": "../../Omarchy/files/omarchy-src/",
			"target": "{{ .User.home }}/"
		}
	]
}
