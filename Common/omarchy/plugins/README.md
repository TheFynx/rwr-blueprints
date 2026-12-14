# Shared shell plugins

Our forks of third-party Omarchy shell plugins live here once. Both
`Linux/Omarchy` and `Linux/Work` import `files.cue` and `configuration.cue`, so
one install serves both trees.

| Plugin | Upstream | What we changed |
|---|---|---|
| `thefynx.security-center` | `tug-benson/omarchy-security-center` 0.1.0 | Manifest identity: id, name and author. Plus a layout fix: the Systemd card sizes to its own content instead of the RKHunter card's height, so its service list stays inside the box. The rest of the scanner panels, CVE ticker and exceptions are unchanged. |

`configuration.cue` installs and enables each fork, so the upstream plugin never
lands next to it.
