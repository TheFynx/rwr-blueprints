// Configuration asset paths are relative to this declaration, including imports.
// The plugin forks live in the sibling omarchy-plugins checkout.
configurations: [{
 name: "shared-themes"
 tool: "omarchy"
 action: "set"
 plugins: [{
  // The stock menu stays off. Our fork declares clonedFrom omarchy.menu, so
  // Omarchy routes all menu summons and routes to it.
  id: "omarchy.menu"
  enabled: false
 }, {
  id: "levi.menu"
  source: {path: "{{ .User.home }}/git/thefynx/omarchy-plugins/plugins/levi.menu"}
  enabled: true
  widget: {visible: true, section: "left", index: 0}
 }, {
  // The stock picker stays off: our fork is the picker, and two pickers on one
  // keybind is what sent clicks to the wrong one.
  id: "omarchy.image-picker"
  enabled: false
 }, {
  // Our fork is the picker. It answers the image-picker summons because it
  // declares that clone, and it carries the 4.6 background-summon fix.
  id: "thefynx.theme-manager"
  source: {path: "{{ .User.home }}/git/thefynx/omarchy-plugins/plugins/thefynx.theme-manager"}
  enabled: true
 }, {
  // The upstream picker is gone, not merely off. An "enabled: false" entry
  // with no source fails the whole Omarchy run on a machine that never had
  // it: rwr reports the plugin unavailable before it installs anything.
  // "absent" is a no-op there and removes an rwr-installed copy elsewhere.
  id: "io.github.mtolhuys.theme-manager"
  state: "absent"
 }]
 theme: {name: "eighties-action", active: true}
 hooks: [
  {event: "theme-set", name: "50-omasettings-render", source: "src/hooks/50-omasettings-render"},
  {event: "theme-set", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
  {event: "post-boot", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
 ]
}]
