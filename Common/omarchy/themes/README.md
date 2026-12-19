# Shared desktop themes

Every desktop theme for the Omarchy builds lives here once. The payload holds
six themes, their wallpapers, icons, font, lock designs, and the hook that
applies a palette to apps outside Omarchy's own theming. `Linux/Omarchy` and
`Linux/Animation` import these files. Neither keeps a copy.

## Blueprints

Three CUE files, each imported by the tree that needs that section:

| File | Section | What it does |
|---|---|---|
| `files.cue` | `directories` | Copies `src/home` into `~` (themes, lock designs, icon themes, font). Also copies `src/minecraft/backgrounds` into each of the three Minecraft theme directories. |
| `packages.cue` | `packages` | Installs the Qt theming tools, ImageMagick and Pillow for the icon and wallpaper scripts, and the `go` and `vulkan-icd-loader` packages the tooling needs. |
| `configuration.cue` | `configurations` | Enables `levi.menu` as the menu clone and `thefynx.theme-manager` as the picker, disables the stock menu and picker, activates `eighties-action`, and registers the theme hooks. |

Sources in `files.cue` are written as `../../../Common/...`. That works because
rwr resolves them against the importing tree's `files/` directory, not this one.

## Themes

| Theme | Palette | Wallpapers |
|---|---|---|
| `midgar-mako` | Final Fantasy VII, dark blue and mako green | 14 upscaled pieces in the theme directory |
| `minecraft-deepstone` | cave stone | 4 shared pieces from `src/minecraft/backgrounds` |
| `minecraft-nether` | netherrack and lava | same 4 |
| `minecraft-end` | end stone and void | same 4 |
| `autobot-ark` | Transformers G1 Autobots, black space with crimson and electric blue | 4 Autobot pieces at 3840x2160 |
| `decepticon-nemesis` | Transformers G1 Decepticons, void black with Decepticon violet | 6 Decepticon pieces at 3840x2160 |
| `tmnt-half-shell` | Teenage Mutant Ninja Turtles, sewer black and turtle green with bandana accents | 9 character pieces at 3840x2160 |
| `eighties-action` | Eighties action, chrome steel with neon red and cyan on VHS black | 8 action pieces at 3840x2160 |

All eight are installed. Only `midgar-mako` is activated, in
`configuration.cue`. Switch with `omarchy theme set <theme>` or the theme
manager plugin. The Minecraft themes ship no `backgrounds/` of their own. The
4 images are stored once under `src/minecraft/` and copied into each of the
three directories, so a re-crop touches one file instead of three.

The two Transformers themes form a faction pair: same layout, same icon
vocabulary, opposite insignia, and split art: the Autobot wallpapers ship with
`autobot-ark`, the Decepticon ones with `decepticon-nemesis`. Each carries a
`background-sources.md` recording the supplied source and the export chain per
file. The insignia in the bar, the icon theme and the lock design were traced
from the emblem art supplied for the theme, so they match it rather than
approximating it.

`src/minecraft/original-backgrounds/`, `src/midgar/original-backgrounds/` and
`src/g1/original-backgrounds/` are the source art the deployed wallpapers were
derived from. Nothing copies them. They are kept for regenerating a wallpaper.
The G1 originals are the supplied 1672x941 PNGs; `fynx assets upscale` turns
them into the 3840x2160 exports the themes ship.

## Theme picker plugin

`thefynx.theme-manager` is our fork of `mtolhuys/omarchy-theme-manager` 0.10.7
(upstream commit `b27ec27`). It lives in the
[thefynx/omarchy-plugins](https://github.com/TheFynx/omarchy-plugins) repository
under `plugins/thefynx.theme-manager/`. `FORK.md` inside it records what we
changed:

- The Omarchy 4.6 background summon (`SUPER+CTRL+SPACE`, `SUPER+CTRL+W`, the
  Background menu) now starts Omarchy's own wallpaper switcher instead of
  closing on the first click, which is the fix from upstream PR #10.
- `Ctrl+P` on a highlighted wallpaper derives a palette from it, writes the
  theme's `colors.toml`, `shell.toml` and `hyprland.lua`, backs the originals
  up once as `colors.base.toml` and friends, then applies only the bar and
  window borders. Apps and the browser keep their own dark theme.
- `palette-from-wallpaper.py` and `apply-palette.sh` do the work; both run from
  the plugin folder.

`configuration.cue` installs the plugin from `omarchy-plugins`. It keeps the
upstream plugin and the first-party picker off, so one keybind has one picker.

## Palette integration

Omarchy themes its own surfaces. `src/home/.config/omarchy/theme-integration/`
covers the rest. `apply.py` reads `profiles.json`, which maps each theme slug to
an icon theme and a lock design. On activation it swaps the icon theme, sets
the lock-explorer design, and writes GTK 3/4, Qt5ct, Qt6ct and XSettings from
the theme's `colors.toml`.

It also records what it replaced in
`~/.local/state/omarchy/theme-integration/state.json`. When the active theme is
not one of ours, it restores those files, so leaving a theme does not leave the
desktop half-recolored. The same code migrates state from the old
`minecraft-integration` directory, which remains as a compatibility shim.

`src/home/.local/share/icons/` holds one icon theme per theme
(`Midgar-Mako`, `Minecraft-Deepstone`, `Minecraft-Nether`, `Minecraft-End`,
`Autobot-Ark`, `Decepticon-Nemesis`).
`src/home/.local/share/fonts/` holds the Minecraft pixel font with its OFL
licence. `files.cue` copies both into `~/.local/share/`.

## Hooks

| Event | Hook | Effect |
|---|---|---|
| `theme-set` | `50-omasettings-render` | Renders the Omarchy settings panel colors from the active palette |
| `theme-set` | `90-minecraft-integration` | Runs `apply.py` for the theme that was set |
| `post-boot` | `90-minecraft-integration` | Re-runs `apply.py`, so a theme activated before login still has its GTK/Qt colors |

Hook and plugin `source` paths resolve relative to the declaring CUE file, so
they stay inside this directory.

## Lock designs

`src/home/.config/omarchy/lock-designs/` holds `Midgar.qml`, `Minecraft.qml`,
`Autobot.qml`, `Decepticon.qml`, `Eighties.qml` and `Tmnt.qml` for lock-explorer.
Each design uses the theme's `menu.svg` as the header emblem and a row of
distinct theme icons. Do not repeat `insignia.svg` in that row. In several
themes it is the same file as `menu.svg`. `profiles.json` names the design each
theme wants. `apply.py` sets it through the lock-explorer plugin settings.

The two Transformer designs draw the faction insignia from the active theme's
`assets/menu.svg`, over the energy, blaster and gear row, and sign off with the
faction motto. The bar menu uses that same `menu.svg`, so the insignia appears
in the bar, the menu and the lock screen from one file.

## Midgar screensaver retirement

Midgar used to ship an adaptive screensaver. It is gone.
`Linux/Omarchy/scripts/retire-midgar-screensaver.sh` runs on every Omarchy
apply. It removes what an older machine still has: the launcher, the `levi.idle`
clone, the branding hook, and the theme copy. A replaced
`branding/screensaver.txt` is restored from its saved copy. A machine that is
already clean is left unchanged. Only the Omarchy tree runs the script, and
Animation inherits that tree's scripts.

## Idle timers

The themes do not own them. `Linux/Omarchy/configuration/omarchy.cue` declares
`screensaver: 600` and `lock: 900`, with the lock-explorer display blank at
`blankMs: 60000`. See the root README for why those values are what they are.
