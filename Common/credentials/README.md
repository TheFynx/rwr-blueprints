# Delayed credential setup

Requires the RWR credentials processor feature.

Five trees import `gpg.cue` from this directory and set
`except: ["credentials"]` in their init files: Arch, Omarchy, Animation, Debian
and Ubuntu. Their ordinary `rwr run all` therefore leaves managed vault access
out.

The other five declare no credentials at all. PopOS, OpenMandriva and Work never
reference the file, and macOS and Windows carry no credentials wiring.

- Restore/configure the signing identity: `rwr run credentials --profile bitwarden`
- Provider installation/login only: `rwr run credentials --profile bitwarden-setup`
- Explicit backup: `rwr run credentials --profile gpg-backup`
- Machine setup with explicit exclusion: `rwr run all --except credentials`

GPG is invoked directly by RWR. No shell script or jq orchestrates credential work. The provider, attachment bindings, passphrase declaration, fingerprint, and native tasks all live in `gpg.cue`. Edit that one shared file when rotating keys. Ultimate ownertrust and Git commit signing are explicitly requested by the restore task, preserving the previous personal workflow.

The named Bitwarden connection uses a separate CLI data directory under the OS config directory's `rwr/credential-providers/`. Login/MFA and unlock happen during the explicit run. An unlocked session lives only for that RWR process. Installation, imported keys, trust and Git configuration persist. Your existing Bitwarden CLI account is not logged out or reconfigured. No broad `bw_session` or passphrase exposure to scripts is needed.

Backups retain the old attachment until the replacement is downloaded and verified. The optional revocation certificate is included when present locally. No live restore or backup is performed by repository validation.
