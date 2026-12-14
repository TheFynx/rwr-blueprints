# Eighties Action

A dark eighties action theme: chrome steel, neon red and cyan on VHS black.
Neon red signals focus, cyan the active bar item, and magenta edges the third
window border colour. It carries the action icons of the decade: RoboCop,
ED-209, Judge Dredd, the Terminator, Ash, the Predator and the xenomorph.

## Desktop design

- Native `shell.toml` styles all 13 shell sections.
- A 30px bar, flat panels, red selected rows, cyan tooltip outlines.
- `colors.toml` is the single palette for Omarchy's generated app styles.

## Backgrounds

Eight character wallpapers at 2688x1512 upscaled to 3840x2160. RoboCop appears
once, holding his gun up. The five personal headshots in the source folder are
not part of this theme. `background-sources.md` records the
export chain per file.

## Icons

The bar menu draws a striped retro sun (`assets/menu.svg`). The icon theme is
the stock `Adwaita`. The lock design is `Eighties.qml`. Its icon row adds a VHS
cassette, an audio cassette and a play symbol (`assets/vhs.svg`,
`assets/tape.svg`, `assets/play.svg`).

## Regenerating

The theme is hand-authored: edit `colors.toml`, `shell.toml` or `hyprland.lua`
and re-apply the theme with `omarchy theme set "Eighties Action"`.
