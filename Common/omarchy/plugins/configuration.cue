// Plugin wiring shared by every Omarchy tree that imports it.
configurations: [{
 name: "shared-plugins"
 tool: "omarchy"
 action: "set"
 plugins: [{
  id: "thefynx.security-center"
  source: {path: "src/thefynx.security-center"}
  enabled: true
 }]
}]
