# Shared shell plugins

Our forks of third-party Omarchy shell plugins live here once. Both
`Linux/Omarchy` and `Linux/Work` import `files.cue` and `configuration.cue`, so
one install serves both trees.

| Plugin | Upstream | What we changed |
|---|---|---|
| `thefynx.security-center` | `tug-benson/omarchy-security-center` 0.1.0 | Manifest identity only so far: id, name and author. The scanner panels, CVE ticker and exceptions are unchanged. |

`configuration.cue` installs and enables each fork, so the upstream plugin never
lands next to it.
