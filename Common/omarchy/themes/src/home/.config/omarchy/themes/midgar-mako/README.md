# Midgar Mako

A complete, user-owned Final Fantasy VII theme for Omarchy Quattro. Midnight steel and silver form the working surfaces. Mako mint signals focus, cyan and violet suggest linked materia, faded gold marks alerts and tooltips, and red remains reserved for errors.

## Desktop design

- Native `shell.toml` styles all 13 shell sections: bar, shared borders, controls, spacing, typography, popups, tooltips, notifications, launcher, menus, authentication, lock input, and background picker.
- A 30px bar, deep blue menu cards, mint selected rows, silver text, gold tooltip outlines, and clear hover/focus states keep the desktop readable.
- `colors.toml` remains the single palette for Omarchy's generated app styles.
It covers Alacritty, Foot, Ghostty, Kitty, btop, Chromium-family browser
chrome, Helix, Neovim/Aether, VS Code, Obsidian, Claude, Pi, keyboard RGB,
terminal menu colors, and preview-picker styles. Omarchy also synchronizes
running terminal and tmux colors, plus GTK dark mode. Installed app and
hardware support decides which integrations are visible on a given machine.

## Backgrounds

Fourteen wallpapers participate in the normal theme background picker and rotation:

1. `backgrounds/midgar-mako.png`: original Cloud overlooking Midgar.
2. `backgrounds/sector-5-sanctuary.png`: moonlit church, flowers, and Aerith.
3. `backgrounds/lifestream.png`: luminous cavern and Cloud overlooking the planet's energy.
4. `backgrounds/cloud-vs-sephiroth.png`: a moonlit duel above Midgar.
5. `backgrounds/cloud-buster-sword.png`: Cloud with his sword planted on a rocky overlook.
6. `backgrounds/sephiroth-nibelheim.png`: Sephiroth walking through the flames.

Eight more solo portraits complete the original party: Tifa, Barret, Aerith, Red XIII, Yuffie, Cait Sith, Cid, and Vincent. See `party-wallpapers.md` for their filenames and settings.

All fourteen wallpapers are reviewed Real-ESRGAN x4plus upscales. The original
Midgar scene is exported at 3840×2160. The thirteen 16:10 scenes are 3840×2402,
preserving the full compositions. Originals are kept once, in
`Common/omarchy/themes/src/midgar/original-backgrounds`.
These are AI upscales, not native 4K generations. Prompt files remain alongside
the theme. The reusable CLI is `fynx assets upscale` from `~/git/thefynx/cli`.

```sh
omarchy theme bg next
```

## Screensaver and idle

Midgar Mako ships no screensaver. The shared hook copies a theme's
`screensaver.txt` only when the theme has one. This theme has none, so the hook
restores the branding that was there before.

Every apply also runs `retire-midgar-screensaver.sh` from the Omarchy tree, and
Animation inherits that tree's scripts. It removes a leftover launcher, a
`levi.idle` clone, a `40-midgar-branding` hook, or a theme copy. It also
restores a replaced `branding/screensaver.txt` from its saved copy.

Idle timings belong to the tree's `configuration/omarchy.cue`, not to this
theme. Omarchy declares `screensaver: 600` and `lock: 900`, and Animation
imports that file. The Work tree declares `screensaver: 1500` and
`lock: 1800`. All three blank the lock screen after 60 seconds
(`blankMs: 60000`).

## Apply

The theme is deployed to `~/.config/omarchy/themes/midgar-mako` from
`Common/omarchy/themes/src/home/.config/omarchy/themes/midgar-mako/` in this
repo. Reapply it with:

```sh
omarchy theme set midgar-mako
```

A plain copy of this theme directory provides the native visual styling on
another Omarchy system. The shared theme blueprint
(`Common/omarchy/themes/packages.cue`) installs what the integration needs,
including Python, ImageMagick, Pillow, `yaru-icon-theme`, the Qt 5/6 control
tooling, curl and unzip. Nothing in that list is specific to this theme.

## Validation

Validation covered TOML/JSON parsing, Lua syntax, a native Hyprland reload with
no config errors, and the shared hook's activate, reapply and restore passes.

## Mako and materia integration

The shared theme hook selects an inventory-inspired Mako lock layout. It
carries five materia colors, the existing password and fingerprint controls,
a meteor menu emblem, and Mako folder and app icons with Yaru fallback
coverage. It also installs GTK 3/4 and Qt 5/6 palettes and controls. The
lock layout keeps four-pixel corners. Mint and cyan borders retain the dark
Midgar appearance. The stock screensaver stays in use, and the retired
adaptive screensaver is not reintroduced.

FF7 and Minecraft share `~/.config/omarchy/theme-integration/apply.py` and
`profiles.json`. The existing `90-minecraft-integration` hook name is retained
for compatibility, but now runs this shared implementation. Leaving these themes
restores prior app files, cursor and lock layout. State is private under
`~/.local/state/omarchy/theme-integration`. No runtime state is vendored.

Native assets can be rebuilt with `fynx theme build midgar`. Persistent builder
sources live in the CLI project. Rebuilding overwrites generated native assets,
so review manual changes first. Reapply the theme afterward, and reopen existing
GTK/Qt application windows if needed.

The boot and LUKS passphrase screen is themed by the lock-explorer plugin as
a snapshot of the active lock design. A snapshot is a live render at the
display's own geometry, applied with one polkit confirmation. It is
machine-local, so you take one on each machine. Bullets land inside the
design's own box. Snapshots are private state under
`~/.local/state/omarchy/lock-explorer-snapshots`. No boot-screen art is vendored.

In the Boot tab (`omarchy-shell lock exploreTab boot`), press "+ Snapshot this
lock screen" to apply the active design as the boot background. Apply the
theme first (`midgar-mako` or a `minecraft-*`), which lets `apply.py` set the
lock design, then take the snapshot again after a design edit.
`omarchy-shell lock setBoot stock` restores the stock screen.
