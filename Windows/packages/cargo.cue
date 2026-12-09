{
	"packages": [
		// funzzy is left out: its crate depends on the Unix-only `nix` crate
		// unconditionally and runs jobs through `$SHELL -c` with unix process
		// groups, so `cargo install funzzy` cannot build on Windows at all.
		// Everything else here ships Windows targets or installs from source on
		// Windows (hoard-rs only from source, upstream says do so at your own
		// risk, so it stays).
		{
			"action": "install",
			"names": [
				"bandwhich",
				"bat",
				"bottom",
				"eza",
				"hoard-rs",
				"jwt-cli",
				"mcfly",
				"topgrade",
				"diskonaut",
				"du-dust",
				"difftastic",
				"xh",
				"procs",
				"just",
				"dua-cli",
				"alacritty"
			],
			"package_manager": "cargo"
		}
	]
}
