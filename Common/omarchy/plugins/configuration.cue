// Plugin wiring shared by every Omarchy tree that imports it. The plugin
// sources live in the sibling omarchy-plugins checkout, cloned by
// Common/scripts/omarchy-plugins.sh before configuration runs.
configurations: [{
 name: "shared-plugins"
 tool: "omarchy"
 action: "set"
 plugins: [{
  id: "thefynx.security-center"
  source: {path: "{{ .User.home }}/git/thefynx/omarchy-plugins/plugins/thefynx.security-center"}
  enabled: true
 }, {
  // TheFynx Spotify. The built-in librespot receiver is off because Spotify
  // refuses audio keys to librespot on this account; local playback goes
  // through Spotify Soloist as an external Connect receiver.
  id: "quickshell.spotify"
  source: {path: "{{ .User.home }}/git/thefynx/omarchy-plugins/plugins/quickshell.spotify"}
  enabled: true
  settings: {builtInReceiver: "Off"}
 }]
}]
