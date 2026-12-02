# Midgar Mako

A complete, user-owned Final Fantasy VII theme for Omarchy Quattro. Midnight steel and silver form the working surfaces. Mako mint signals focus, cyan and violet suggest linked materia, faded gold marks alerts and tooltips, and red remains reserved for errors.

## Desktop design

- Native `shell.toml` styles all 13 shell sections: bar, shared borders, controls, spacing, typography, popups, tooltips, notifications, launcher, menus, authentication, lock input, and background picker.
- A 30px bar, deep blue menu cards, mint selected rows, silver text, gold tooltip outlines, and clear hover/focus states retain everyday readability.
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
preserving the full compositions. Originals are retained locally in
`original-backgrounds/` and once in `Common/omarchy/themes/src/midgar/original-backgrounds`.
These are AI upscales, not native 4K generations. Prompt files remain alongside
the theme. The reusable CLI is `fynx assets upscale` from `~/git/thefynx/cli`.

```sh
omarchy theme bg next
```

## Screensaver
For this theme it selects Foot with its own font settings. It waits for the
real fullscreen terminal size to settle, then fits the complete drawing with
margins. A size change triggers a fresh fit. A slow 30fps mint, cyan, and
violet gradient keeps the artwork visible throughout the animation.
```sh
~/.config/omarchy/screensaver/launch force
```

The stock `omarchy launch screensaver` command still uses Omarchy's packaged renderer and terminal font. It receives a compact 30-row fallback drawing while Midgar Mako is active. Use the menu or command above for the full-detail adaptive rendering. Other themes delegate to the stock launcher. A theme-set hook saves/restores the prior branding. It does not modify packaged Omarchy files.

Idle remains 150 seconds. Lock remains 300 seconds. This machine's existing `levi.idle` clone and menu action already call the user launcher.

## Apply and maintain

The working source is `/home/levi/Work/midgar-mako`. The installed theme is `~/.config/omarchy/themes/midgar-mako`.

```sh
# Reinstall this machine's companion launcher/hook, back up, and apply:
./integration/install.sh
# Reapply the installed theme only:
omarchy theme set midgar-mako
```

A plain copy of this theme directory provides native visual styling on
another Omarchy system. The companion launcher also needs Foot, Python 3,
ttfx, jq, socat, and an idle/menu integration that invokes it. These
dependencies are already installed here. No theme-specific package installs
were required.

## Validation and backup

Verified TOML/JSON parsing, Lua and shell syntax, native Hyprland reload with no config errors, theme-hook activate/reapply/restore, and artwork fitting at six terminal sizes. A live full-screen capture confirms the complete centered figure, sword, and boots. The full original text is retained at native display dimensions.

To undo this expansion while keeping the earlier Midgar version: restore
`themes/midgar-mako` and `screensaver` from the backup. Remove only
`hooks/theme-set.d/40-midgar-branding`. Restore `branding/screensaver.txt`
from the backup. Then reapply Midgar Mako.
## Mako and materia integration
The shared theme hook selects an inventory-inspired Mako lock layout. It
carries five materia colors, the existing password and fingerprint controls,
a meteor menu emblem, and Mako folder and app icons with Yaru fallback
coverage. It also installs GTK 3/4 and Qt 5/6 palettes and controls. The
lock layout keeps four-pixel corners.
mint/cyan borders retain the dark Midgar appearance. The stock screensaver stays
in use. The retired adaptive screensaver is not reintroduced.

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
display's own geometry, applied with one polkit confirmation, so it is
machine-local. Bullets land inside the design's own box. Take the snapshot
again when the tab marks the boot screen out of date, for example after a
design edit.
repeat the steps on each machine. Snapshots are private state under
`~/.local/state/omarchy/lock-explorer-snapshots`. No boot-screen art is vendored.

In the Boot tab (`omarchy-shell lock exploreTab boot`), press "+ Snapshot this
lock screen" to apply the active design as the boot background. The passphrase
Boot resync is off in the plugin entry (`bootResync: false`). With resync
on, the plugin re-renders the pinned snapshot under the current theme.
Theme-coupled designs like these paint wrong assets into the wrong card, so
theme switches leave an installed boot screen untouched while resync stays
off. `omarchy-shell lock setBootResync on` turns resync back on.
Design swaps repeat the theme-then-snapshot step. Apply the profile theme
(`midgar-mako` or a `minecraft-*`), which lets `apply.py` set the lock
design. Then take the snapshot again in the Boot tab.
`omarchy-shell lock setBoot stock` restores the stock screen.
removes the boot theme again.
