{
	"directories": [
		// Alacritty on Windows only looks for %APPDATA%\alacritty\alacritty.toml
		// (there is no ~/.config lookup on this platform), while .User.home is
		// the profile directory (C:\Users\<name>). So the payload goes to
		// AppData\Roaming and lands in exactly the directory Alacritty reads.
		{
			"action": "copy",
			"name": "alacritty",
			"source": "./src/",
			"target": "{{ .User.home }}/AppData/Roaming/"
		},
		{
			"action": "copy",
			"name": "Wallpapers",
			"source": "./src/",
			"target": "{{ .User.home }}/Pictures/"
		}
	],
	"files": [
		// Static dotfiles: no template variables in any of them, so a plain copy
		// is right. Anything with template variables belongs in dots.cue instead.
		{
			"action": "copy",
			"names": [
				".aliases",
				".exports",
				".functions",
				".gitignore"
			],
			"source": "./src/dotFiles/",
			"target": "{{ .User.home }}/"
		}
	]
}
