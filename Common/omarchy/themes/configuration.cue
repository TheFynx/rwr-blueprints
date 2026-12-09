// Configuration asset paths are relative to this declaration, including imports.
configurations: [{
 name: "shared-themes"
 tool: "omarchy"
 action: "set"
 plugins: [{
  // The menu clone keeps its own id: Omarchy loads the first-party plugin
  // when a clone claims its id, and the bar then loses the faction insignia.
  // Menu routes still reach omarchy.menu, which the shell provides.
  id: "levi.menu"
  source: {path: "src/levi.menu"}
  enabled: true
  widget: {visible: true, section: "left", index: 0}
 }, {
  // Our fork of mtolhuys/omarchy-theme-manager: the theme and wallpaper picker,
  // with the Omarchy 4.6 background summon fixed and Ctrl+P applying a palette
  // derived from the highlighted wallpaper to the bar and window borders.
  id: "thefynx.theme-manager"
  source: {path: "src/thefynx.theme-manager"}
  enabled: true
 }, {
  // The fork is a clone of the first-party picker, and two pickers on one
  // keybind put clicks on the wrong one. The upstream plugin is replaced by
  // the fork, so it and the first-party picker stay off.
  id: "io.github.mtolhuys.theme-manager"
  enabled: false
 }, {
  id: "omarchy.image-picker"
  enabled: false
 }]
 theme: {name: "midgar-mako", active: true}
 hooks: [
  {event: "theme-set", name: "50-omasettings-render", source: "src/hooks/50-omasettings-render"},
  {event: "theme-set", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
  {event: "post-boot", name: "90-minecraft-integration", source: "src/hooks/90-minecraft-integration"},
 ]
}]
