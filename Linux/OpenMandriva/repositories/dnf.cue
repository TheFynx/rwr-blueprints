// Only vendors that publish their own OpenMandriva-compatible RPMs are listed
// here; everything else uses OpenMandriva's own repositories. Fedora's
// rpmfusion and docker-ce repositories are built against Fedora's library
// versions, and their release RPM URLs carry a $(rpm -E %fedora) that has
// nothing to expand to on this distro, so neither can be used.
{
	"repositories": [
		{
			"action": "add",
			"key_url": "https://brave-browser-rpm-release.s3.brave.com/brave-core.asc",
			"name": "brave-browser",
			"package_manager": "dnf",
			"url": "https://brave-browser-rpm-release.s3.brave.com/x86_64/"
		},
		{
			"action": "add",
			"key_url": "https://dl.google.com/linux/linux_signing_key.pub",
			"name": "google-chrome",
			"package_manager": "dnf",
			"url": "https://dl.google.com/linux/chrome/rpm/stable/x86_64"
		},
		{
			"action": "add",
			"key_url": "https://packages.microsoft.com/keys/microsoft.asc",
			"name": "vscode",
			"package_manager": "dnf",
			"url": "https://packages.microsoft.com/yumrepos/vscode"
		}
	]
}
