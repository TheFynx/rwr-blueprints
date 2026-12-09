{
	"repositories": [
		// Only tap this tree installs from: the reeve cask. A tap nothing pulls
		// from is another remote to fetch on every brew update.
		{
			"action": "add",
			"name": "reeveops_tap",
			"package_manager": "brew",
			"url": "reeveops/tap"
		}
	]
}
