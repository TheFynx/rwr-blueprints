# TMNT Half Shell

A dark Teenage Mutant Ninja Turtles theme. Sewer black holds the surfaces,
turtle green signals focus and selection, and the four bandana colours
(Leo blue, Raph red, Donnie purple, Mikey orange) carry the accent hues.
Orange marks the active bar item, red stays for errors.

## Desktop design

- Native `shell.toml` styles all 13 shell sections: bar, borders, controls,
  spacing, font, popups, tooltips, notifications, launcher, menu, polkit, lock
  and image picker.
- A 30px bar, flat sewer panels, green selected rows, orange tooltip outlines.
- `colors.toml` is the single palette for Omarchy's generated app styles.

## Backgrounds

Nine character wallpapers, each exported at 3840x2160 from a 1672x941 source:
Krang, April O'Neil, Casey Jones, Michelangelo, Shredder, Master Splinter,
Donatello, Raphael and Leonardo. `background-sources.md` records the export
chain per file.

## Icons

The bar menu draws a turtle shell (`assets/menu.svg`). The icon theme is the
stock `Adwaita`, so app icons stay neutral. The lock design is `Tmnt.qml`. Its
icon row adds a pizza slice, a manhole cover and an ooze drip
(`assets/pizza.svg`, `assets/manhole.svg`, `assets/ooze.svg`).

## Regenerating

The theme is hand-authored: edit `colors.toml`, `shell.toml` or `hyprland.lua`
and re-apply the theme with `omarchy theme set "TMNT Half Shell"`.
