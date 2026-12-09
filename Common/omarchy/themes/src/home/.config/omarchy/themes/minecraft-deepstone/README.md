# Minecraft theme family

Three additional user-owned Omarchy themes:

- `minecraft-deepstone`: deepslate, grass green, diamond cyan, torchlight.
- `minecraft-nether`: blackstone, ember copper, crimson, muted gold.
- `minecraft-end`: obsidian, amethyst, pale End-stone, spectral cyan.

Switch using `omarchy theme set minecraft-deepstone` (or one of the other two slugs).
Use `omarchy theme bg next` or the Omarchy background picker to browse scenes.
Switch back to Midgar Mako with `omarchy theme set midgar-mako`.
The palette feeds Omarchy's current built-in templates. It covers Ghostty,
Alacritty, Foot, fish starship variables, btop, GTK, and Qt. Omarchy
regenerates these files from the palette when the theme activates. `shell.toml`
supplies detailed shell colors, solid deepslate panels, ore-tinted control
states, square window/panel geometry, subtle shadows, and matching Yaru icons.
Existing plugin layouts, input settings, fonts, and monitor setup are retained.
Installed applications receive the integrations supported by Omarchy. Application
restarts can be needed to display their new colors.

Four custom built-in ImageGen scenes are included: Overworld Sanctuary,
Deepstone Cavern, Nether Forge, and End Observatory. The original generation
resolution was 1672×941. All installed backgrounds are verified 3840×2160
Real-ESRGAN x4plus upscales, not native 4K generations. The blueprint keeps the
original images once, in the shared `src/minecraft/original-backgrounds/`
directory. Prompt provenance is stored in
`minecraft-deepstone/WALLPAPER-PROMPTS.md`.

Shared deployment is maintained in `Common/omarchy/themes` in RWR blueprints.

Upscaling: Real-ESRGAN x4plus at 4×, then Lanczos reduction to 3840×2160.
The results were visually reviewed before application. Real-ESRGAN source:
https://github.com/xinntao/Real-ESRGAN

## Full desktop integration

Minecraft includes a custom inventory lock layout with a pixel clock, health
hearts, a nine-item hotbar, and the plugin's original password and fingerprint
controls. The theme adds a grass-block menu logo. Pixel folder and app icons
keep inherited fallback coverage. GTK 3/4 and libadwaita colors come with
square beveled controls. Qt 5/6 uses matching Fusion palettes and stylesheets.
The screensaver carries Creeper branding.

The hook at `~/.config/omarchy/hooks/theme-set.d/90-minecraft-integration`
applies the integration and restores it when you select another theme. A
post-boot hook reapplies the selected Minecraft integration after login. State
backups are kept under `~/.local/state/omarchy/theme-integration/`. A state file
left at the old `~/.local/state/omarchy/minecraft-integration/` path is migrated
on first run. The shared implementation is
`~/.config/omarchy/theme-integration/apply.py`.
`~/.config/omarchy/minecraft-integration/apply.py` stays as a compatibility
entry point. The custom lock design is
`~/.config/omarchy/lock-designs/Minecraft.qml`, and the menu is the `levi.menu`
plugin at `~/.config/omarchy/plugins/levi.menu/`.

The display font is Press Start 2P (SIL Open Font License). Body and editor
fonts remain readable. Qt integration uses the qt5ct and qt6ct packages. Reopen
existing GTK/Qt application windows to load their new application styles.
The lock layout does not alter authentication or replace PAM handling.
