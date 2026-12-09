# Autobot Ark

A dark, epic Transformers G1 theme for Omarchy, built from a reference piece:
Optimus Prime and Megatron flanking their own insignia against black space, a
rim-lit planet, and ruined spires. Near-black space and gunmetal form the
working surfaces. Crimson plates the bar's active mark, tooltips and errors,
the way it plates Prime's shoulder in the reference. Electric Optimus blue
signals focus, selection and the insignia, and energon cyan edges hover states
and window borders.

## Desktop design

- Native `shell.toml` styles all 13 shell sections: bar, shared borders,
  controls, spacing, typography, popups, tooltips, notifications, launcher,
  menus, authentication, lock input, and background picker.
- A 30px bar, flat black panels, blue selected rows, crimson tooltip outlines,
  and cyan hover edges.
- `colors.toml` remains the single palette for Omarchy's generated app styles:
  Alacritty, Foot, Ghostty, Kitty, btop, Chromium-family browser chrome, Helix,
  Neovim/Aether, VS Code, Obsidian, Claude, Pi, keyboard RGB, terminal menu
  colors, and preview-picker styles.

## Backgrounds

Ten wallpapers rotate in the background picker. Both G1 themes ship the same ten,
so switching faction never leaves the desktop without art. Each is exported at
3840x2160 from a roughly 1672x941 source.

1. `backgrounds/optimus-steel-and-shadows.jpg`: Optimus Prime, steel and shadow.
2. `backgrounds/grimlock-roars.jpg`: Grimlock in mechanical glory.
3. `backgrounds/wheeljack-neon.jpg`: Wheeljack, neon armor portrait.
4. `backgrounds/autobots-assemble.jpg`: the Autobots assembled beneath their HQ.
5. `backgrounds/megatron-neon-commander.jpg`: Megatron, neon commander.
6. `backgrounds/decepticon-armada.jpg`: the Decepticon armada beneath Cybertron.
7. `backgrounds/starscream-crimson.jpg`: Starscream, crimson portrait.
8. `backgrounds/soundwave-tape-deck.jpg`: Soundwave, the tape deck.
9. `backgrounds/devastator-neon-titan.jpg`: Devastator, neon construction titan.
10. `backgrounds/unicron-cosmic-ring.jpg`: Unicron against the cosmic ring.

`background-sources.md` records the supplied source and the export chain per file.

`preview.png` is a render of this theme over `optimus-steel-and-shadows.jpg`,
so the switcher card shows Optimus rather than the shared first background.


## Replacing a background

Omarchy lists whatever sits in `backgrounds/`, so a new wallpaper is a file
drop. Name it for its character (`ratchet-ark-bay.jpg`), keep it at
2560x1440 or larger and landscape, save as JPEG quality 90, then run
`omarchy theme bg next`. Nothing else needs rebuilding: `fynx theme build
transformers` never touches wallpapers. `background-prompts.md` holds the
prompts the set was specified with, so generated art can match.

## Icons

`Autobot-Ark` inherits Yaru-blue and replaces folders, user places, the
terminal, the browser, the code editor and the three dialogs with insignia and
Ark-glyph artwork. The bar menu draws the Autobot insignia itself
(`assets/menu.svg`), and the lock design `Autobot.qml` carries the same crest
with the energon, blaster and gear row.

## Regenerating

```sh
fynx theme build transformers
```

Rebuilds both G1 themes' icons, GTK, Qt and theme assets from `colors.toml`.
It never touches wallpapers, `shell.toml` or `hyprland.lua`. Run
`omarchy theme set "Autobot Ark"` afterwards to reapply.
