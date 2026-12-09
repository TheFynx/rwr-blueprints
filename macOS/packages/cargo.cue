{
	"packages": [
		{
			"action": "install",
			// difftastic and jwt-cli are not here: brew ships both as prebuilt
			// formulae, and difftastic in particular spends minutes compiling
			// its tree-sitter grammars when built as a crate. One install per
			// package, and it is the formula.
			"names": [
				"bandwhich",
				"bat",
				"bottom",
				"eza",
				"funzzy",
				"hoard-rs",
				"mcfly",
				"topgrade",
				"diskonaut",
				"du-dust",
				"xh",
				"procs",
				"just",
				"dua-cli",
				"cargo-cache",
				"cargo-update",
				"codebook-lsp"
			],
			"package_manager": "cargo"
		}
	]
}
