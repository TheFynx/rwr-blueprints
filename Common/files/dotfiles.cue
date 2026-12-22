// Authoritative Linux dotfile deployment. Lives in Common so every tree
// (Linux/Arch, Linux/Omarchy, Linux/Debian, Linux/Ubuntu) imports the same
// content: import this file from a tree's "templates" section. NOTE: rwr
// resolves template/copy sources against the IMPORTING tree's directory, not
// this file's. Every Linux tree sits at Linux/<flavor>/, so
// ../../../Common/... is correct for all of them - do not 'fix' to ./.
{
	"templates": [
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
			"action": "create",
			"name": ".profile",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/"
		},
		{
			"action": "create",
			"name": ".gitconfig",
			"source": "../../../Common/linux-dotfiles/",
			"target": "{{ .User.home }}/",
			"variables": {
				"gitEmail": "levi@fynx.me",
				"gitName": "Levi Smith",
				"signingKey": "4B01A781536D3A8A05D65E63E5A290E73B0C6040"
			}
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
		{
			"action": "copy",
			"name": ".exports",
			"source": "../../../Common/linux-dotfiles/",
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
			"name": "config",
			"source": "../../../Common/ssh/",
			"target": "{{ .User.home }}/.ssh/"
		},
		{
			"action": "create",
			"name": "config.fish",
			"source": "../../../Common/fish/",
			"target": "{{ .User.home }}/.config/fish/"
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
				"fs.fish",
				"git-check.fish",
				"isup.fish",
				"ls.fish",
				"man.fish",
				"rwr.fish"
			],
			"source": "../../../Common/fish/functions/",
			"target": "{{ .User.home }}/.config/fish/functions/"
		},
		{
			// Steam/Wine helpers ride the opt-in gaming profile.
			"action": "copy",
			"names": [
				"_steamapps.fish",
				"dmm.fish",
				"steamid.fish",
				"winedpi.fish",
				"winerun.fish"
			],
			"source": "../../../Common/fish/functions/",
			"target": "{{ .User.home }}/.config/fish/functions/",
			"profiles": ["gaming"]
		},
		{
			// Crush providers (local AI over Tailscale MagicDNS, plus Ollama
			// Cloud via $OLLAMA_API_KEY). Opt-in like the rest of the local AI
			// stack: rwr all --profile ai
			"action": "copy",
			"name": "crushrc",
			"source": "../../../Common/crush/",
			"target": "{{ .User.home }}/.config/crush/",
			"profiles": ["ai"]
		}
	]
}
