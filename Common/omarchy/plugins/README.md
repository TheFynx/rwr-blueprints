# Shared shell plugins

Our custom and forked Omarchy shell plugins live in the
[thefynx/omarchy-plugins](https://github.com/TheFynx/omarchy-plugins) repository.
`Common/scripts/omarchy-plugins.sh` clones it to
`~/git/thefynx/omarchy-plugins` with the system `git`. The repository is
SHA-256, and rwr's git processor cannot clone that format. Omarchy,
Animation, and Work all reach `configuration.cue`, so one checkout and one
install serve those trees.

| Plugin | Upstream | What we changed |
|---|---|---|
| `quickshell.spotify` | `stappmus/Omarchy-Spotify` at `cb1bebf` | TheFynx Spotify fork with open PR fixes, `builtInReceiver: "Off"`, and Soloist local playback. |
| `thefynx.security-center` | `tug-benson/omarchy-security-center` 0.1.0 | Manifest identity, layout fix, UI safety, and tests. |

`configuration.cue` points each Omarchy plugin `source.path` at
`{{ .User.home }}/git/thefynx/omarchy-plugins/plugins/<id>`. The configuration
processor stages the folder and installs it as
`~/.config/omarchy/plugins/<id>`, so the upstream plugin never lands next to
it. The shared scripts install the Soloist user unit on Omarchy, Animation,
and Work. The Soloist API key and one-time pairing stay manual. `files.cue`
stays empty unless a plugin needs an extra copied file.
