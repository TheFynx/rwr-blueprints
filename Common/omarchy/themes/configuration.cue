// Configuration asset paths are relative to this declaration, including imports.
configurations: [{
 name: "shared-themes"
 tool: "omarchy"
 action: "set"
 plugins: [{
  // Stock menu and stock picker. Our clone of the menu and our fork of the
  // picker are kept in the tree but stay off: Omarchy routes menu and
  // background summons to the first-party ids, and replacing them is what
  // broke SUPER+SPACE and SUPER+CTRL+SPACE on this machine.
  id: "omarchy.menu"
  enabled: true
 }, {
  id: "omarchy.image-picker"
  enabled: true
 }, {
  id: "levi.menu"
  source: {path: "src/levi.menu"}
  enabled: false
 }, {
  id: "thefynx.theme-manager"
  source: {path: "src/thefynx.theme-manager"}
  enabled: false
 }, {
  id: "io.github.mtolhuys.theme-manager"
  enabled: false
 }]
 theme: {name: "midgar-mako", active: true}
 hooks: [
  {event: "theme-set", name: "50-omasettings-render", source: "src/hooks/50-omasettings-render"},
  {event: "theme-set", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
  {event: "post-boot", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
 ]
}]
