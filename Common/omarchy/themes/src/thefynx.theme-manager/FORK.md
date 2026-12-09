# TheFynx fork

This plugin is our copy of `mtolhuys/omarchy-theme-manager` 0.10.7, taken at
upstream commit `b27ec27`. The upstream clone stays untouched in
`~/.config/omarchy/plugins/io.github.mtolhuys.theme-manager/`; this folder is
the one we run and edit.

## What we changed

- Manifest: id `thefynx.theme-manager`, name "TheFynx Theme Manager", author
  "TheFynx". `clonedFrom: omarchy.image-picker` stays, so Omarchy's picker
  summon still reaches this plugin.
- `v0200/ImagePicker.qml`: applied the fix from upstream PR #10. Omarchy 4.6
  summons the picker with `{"source":"backgrounds"}` for the Background menu,
  `SUPER+CTRL+SPACE` and `SUPER+CTRL+W`. Upstream 0.10.7 ignored that payload,
  so a click or Enter closed the picker and the wallpaper never changed. The
  picker now answers the summon by starting `omarchy-theme-bg-switcher`.

## Why a copy

Upstream is unmaintained for Omarchy 4.6 (the PR is still open). The fork lives
in this blueprint until it gets its own repository.

## Verify after editing

```sh
node --test tests/*.test.js
omarchy plugin validate .
omarchy restart shell
```
