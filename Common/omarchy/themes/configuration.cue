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
  // The stock picker stays off: our fork is the picker, and two pickers on one
  // keybind is what sent clicks to the wrong one.
  id: "omarchy.image-picker"
  enabled: false
 }, {
  id: "levi.menu"
  source: {path: "src/levi.menu"}
  enabled: false
 }, {
  // Our fork is the picker. It answers the image-picker summons because it
  // declares that clone, and it carries the 4.6 background-summon fix.
  id: "thefynx.theme-manager"
  source: {path: "src/thefynx.theme-manager"}
  enabled: true
 }, {
  id: "io.github.mtolhuys.theme-manager"
  enabled: false
 }]
 theme: {name: "eighties-action", active: true}
 hooks: [
  {event: "theme-set", name: "50-omasettings-render", source: "src/hooks/50-omasettings-render"},
  {event: "theme-set", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
  {event: "post-boot", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
 ]
}]
