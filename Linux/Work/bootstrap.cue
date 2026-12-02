// Install fresh-machine dependencies before anything else shaped them. Same
// list the Omarchy tree bootstraps with; ttfx is an Omarchy-repo package (the
// lock-screen text renderer).
{
 packages: [{
  names: ["openssh", "gnupg", "jq", "foot", "python", "socat", "ttfx"]
  action: "install"
  package_manager: "pacman"
 }]
}
