# AGENTS.md

## What this repository is

This is a personal system-provisioning repository for [rwr](https://github.com/fynxlabs/rwr). It is not an application. There is nothing to compile and no traditional test suite. rwr reads CUE files and applies them to a machine, so validation and dry runs are the main feedback loop.

`README.md` is the long-form design document. It explains why each machine shape exists, profile semantics, hardware workarounds, security policy, and the history behind non-obvious choices. Read it before changing behavior, and update it when behavior changes.

Nested documentation that matters:

| File | Covers |
|---|---|
| `Common/omarchy/themes/README.md` | Theme payload, palette integration, hooks, lock designs |
| `Common/omarchy/plugins/README.md` | How shared shell plugins are installed from `omarchy-plugins` |
| `Common/credentials/README.md` | GPG restore and backup flow |
| `Linux/Animation/README.md` | Animation workstation, NVIDIA and Unreal requirements |
| `Linux/Work/README.md` | Office laptop, fleet guards, runtime identity |
| `../omarchy-plugins/README.md` | Plugin sources, checks, and fork notes |

## Commands

### Validation

```bash
rwr validate . --blueprints            # whole repo, every tree
rwr validate Linux/Arch --blueprints   # one tree, path before the flag
```

- `rwr validate manifest.cue` fails. `manifest.cue` is a manifest, not an init file.
- Warnings that `apt`, `brew`, `chocolatey`, or `scoop` were not found are host-specific. They appear when validating Debian, macOS, or Windows trees from a Linux host. They are not regressions.
- Validation does not render templates, resolve run-time environment variables, or prove that a script is idempotent.

### Profiles

```bash
rwr profiles                         # default config name is omarchy in this repo
rwr profiles --config-name work
rwr profiles --config-name animation
```

### Dry run and apply

```bash
rwr all --init-file ./manifest.cue --config-name omarchy --dry-run
rwr all --init-file ./manifest.cue --config-name work --profile ai
rwr run packages --init-file ./manifest.cue --config-name work --dry-run
rwr run                              # lists processors
```

- `rwr all` is the root shorthand for `rwr run all`.
- `--init-file` accepts `manifest.cue`, the repository path, or the repository URL.
- `--config-name` selects a tree when several match and prevents the interactive picker.
- `--profile` is opt-in. Entries with no `profiles` field are always applied. `--profile all` applies everything.
- The Omarchy distro matches three trees: `omarchy` (the default), `animation`, and `work`.
- Do not run `rwr all` without `--dry-run` unless the task explicitly says to provision the current machine.

### Fresh machine entry point

```bash
./setup.sh
SETUP_DRY=1 ./setup.sh   # print the rwr command instead of running it
```

`setup.sh` refuses to provision root's home and re-execs as the sudo-invoking user. It installs rwr when missing, collects `RWR_*` variables, and runs the chosen tree with `--config-name`. Preset environment variables win over its prompts.

### Omarchy plugins (separate repo)

The plugin sources live in `~/git/thefynx/omarchy-plugins`. The shared
Omarchy configuration points at `plugins/<id>` in that checkout. Run plugin
checks from the plugin repo:

```bash
cd ~/git/thefynx/omarchy-plugins
./scripts/check.sh
```

- The theme manager's `npm run quality` chains its JS tests, Python tests, `eslint`, `shellcheck`, `qmllint`, a Prettier check, and `omarchy plugin validate .`.
- `package.json` declares no dependencies. `eslint`, `prettier`, `shellcheck`, `shfmt`, `qmllint`, and the `omarchy` CLI must already be on `PATH`. Node 22 or newer is required.
- `omarchy plugin validate .` passes for every plugin. The theme manager documents `omarchy restart shell` as the manual check after QML edits.

### Documentation

```bash
red-pen-lint README.md
```

Primary docs follow the red-pen rules: short sentences, no em dashes, no semicolons. `README.md`, the Work and Animation READMEs, the credentials README, and the plugins README lint clean. Some vendored theme-manager and theme READMEs still report violations. Do not treat those as a regression you caused.

### Do not run

- `cue fmt` or `cue fmt --check`. The repository does not follow `cue fmt`, and `cue fmt --check --files .` reports most files. Formatting one file creates a large unrelated diff. Match the style of the file you edit instead.
- `rwr all` without `--dry-run` against the current machine unless explicitly asked.

## Architecture

### Manifest and tree selection

`manifest.cue` maps the detected platform to a tree init file:

- `os`: `linux`, `darwin`, `windows`
- `family`: `arch`
- `distro`: `omarchy`, `debian`, `ubuntu`, `pop`, `openmandriva`
- `default: true` on the `omarchy` entry

`rwr` picks a matching configuration. Interactive runs show every match. Headless runs use the default. `--config-name` forces one.

### What a tree contains

Each tree (`Linux/<name>/`, `macOS/`, `Windows/`) has:

- `init.cue`: file selection, processor order, package managers, credential includes, self-checkout target
- `bootstrap.cue`: the pre-processor stage, usually `directories`, `packages`, and `ssh_keys`
- the processor directories the tree uses, such as `packages/`, `files/`, `scripts/`, `services/`, `users/`, `git/`, `configuration/`, `ssh_keys/`, `fonts/`, and `repositories/`
- payload directories beside the CUE, for example `files/src/` or `files/omarchy-src/`

Processor directory names and CUE section names differ slightly. `files/` holds `directories`, `files`, and `templates` sections. `configuration/` holds `configurations`. A single CUE file can declare several sections, and rwr routes each section to its own processor.

### Init file shape

```cue
blueprints: {
    format: "cue"
    location: "."
    except: ["credentials"]
    includes: ["../../Common/credentials/gpg.cue"]
    git: {target: "{{ .User.home }}/git/thefynx/rwr-blueprints", url: "..."}
    order: ["ssh_keys", "packages", "scripts", "users", "files", "services", "git", "configuration"]
}
packageManagers: [{name: "yay", action: "install"}]
```

- `order` is exhaustive when present. A processor left out is silently skipped. macOS reorders `configuration` before `scripts` for this reason. Windows omits `order` and takes rwr's default.
- `except: ["credentials"]` keeps managed vault access out of ordinary runs even though `includes` pulls in the shared credential declarations.
- `packageManagers` installs the helpers a tree targets, such as `yay`, `brew`, `cargo`, `chocolatey`, or `scoop`.
- `bootstrap.cue` is not listed in `order`. It runs before the processors and is guarded by rwr's run-once marker. `rwr run bootstrap` ignores that marker.

### Processor order

Available processors, as reported by `rwr run`: `bootstrap`, `configuration`, `credentials`, `files`, `fonts`, `git`, `packages`, `repository`, `scripts`, `services`, `ssh_keys`, `users`. The CLI calls the repository processor `repository`, while the canonical type and directory name is `repositories`. Both spellings are accepted, and macOS orders `repositories`.

The trees order them differently for real reasons. Arch runs `scripts` before `packages` so rename-migration purges land before installs. Omarchy runs `packages` before `scripts` because its scripts build `fynx`, which needs the Go toolchain from packages. Work and Animation also put packages first. macOS runs `configuration` before `scripts` so Dock defaults land before the Dock script restarts it.

Only Omarchy, Animation, and Work have an `ssh_keys` module, and they run it first. Arch, PopOS, OpenMandriva, macOS, and Windows declare their key in `bootstrap.cue`. Debian and Ubuntu declare no SSH key because their git clones use HTTPS.

### Shared modules

`Common/` holds things used by more than one tree:

- `files/dotfiles.cue`, `files/app-configs.cue`
- `packages/arch/`, `packages/debian/`
- `scripts/`: data drives, workspace, printer, no-dictation, Omarchy dock, pinned nvim, the `omarchy-plugins` checkout (a script because rwr's git processor cannot clone a SHA-256 repository)
- `users/users.cue`, `git/git.cue`
- `credentials/gpg.cue`
- `tools/fynx.cue`, `tools/red-pen.cue`
- `omarchy/themes/`, `omarchy/plugins/` (plugin sources live in the sibling `omarchy-plugins` checkout), shared `scripts/soloist.*`
- `crush/crushrc`, `fish/`, `linux-dotfiles/`, `ssh/`

A tree pulls a section in with an `import` entry inside that section:

```cue
templates: [{import: "../../../Common/files/dotfiles.cue"}]
directories: [{import: "../../../Common/omarchy/themes/files.cue"}]
scripts: [{import: "../../../Common/scripts/workspace.cue"}]
```

An import entry can also carry `profiles`, which gates the imported set.

A configuration section uses `tool` plus `import`:

```cue
configurations: [{
    tool: "omarchy"
    import: "../../../Common/omarchy/themes/configuration.cue"
}]
```

### Configuration processor

`configurations` entries drive app state rather than files. The tools in use are `omarchy`, `macos_defaults`, `dconf`, and `gsettings`. The last two appear only in the PopOS tree for desktop settings.

The Omarchy configuration manages plugins, their settings, shell state, theme selection, default apps, and theme hooks. It reconciles only what is declared and preserves unrelated configuration. Do not replace `shell.json` wholesale when a declared setting will converge.

`macos_defaults` can write only one scalar per entry. Arrays and nested dictionaries, such as Dock tiles and whole plists, cannot be expressed as `macos_defaults` entries. They go through scripts instead.

## Path resolution rules

These are the biggest source of broken changes.

1. For a section imported from `Common/`, `source` resolves from the importing tree's section directory. It does not resolve from the Common file that declares it. `Common` modules therefore write sources as `../../../Common/...`. The comments at the top of `Common/files/dotfiles.cue` and the shared `Common/scripts/*.cue` files say this explicitly. Do not "fix" these paths to `./`.
2. For a tree's own CUE file, `source` is relative to that file's directory. `Linux/Omarchy/files/omarchy.cue` uses `./omarchy-src/`.
3. For `configuration` entries, plugin and hook `source` paths resolve relative to the declaring CUE file unless they are absolute. `Common/omarchy/themes/configuration.cue` and `Common/omarchy/plugins/configuration.cue` render `{{ .User.home }}/git/thefynx/omarchy-plugins/plugins/<id>` to an absolute path, so they stay valid when imported.
4. Template and copy `target` paths are absolute, almost always under `{{ .User.home }}`.

When a source path looks wrong, verify it against the importing tree file, not the shared module.

## Templating and variables

rwr renders Go template text over the raw CUE file before CUE parses it. Consequences:

- A template action must not contain a `\"` escape. Backquote the key inside the action: `` {{ index .UserDefined `USERNAME` }} ``.
- Comments are templated too. A comment must not contain template syntax in braces.
- A file delivered by a blanket `copy` of a directory ships its template text unrendered. Put templated files in a `templates` entry or a separate `src/templates/` directory, as macOS does.
- Available values include `.User.home`, `.User.username`, and `.System.os`.
- `RWR_*` environment variables land in `.UserDefined` with case preserved. `RWR_WORKGITNAME` becomes `WORKGITNAME`.
- Keys declared under an init file's `variables.userDefined` are lowercased by viper. An uppercase default declared there never binds. That is why the users blueprint reads `` index .UserDefined `USERNAME` `` and falls back to `.User.username`.
- No tree declares a username default. `RWR_USERNAME` or the invoking account decides who is shaped.

## Profiles

- Profiles are opt-in. Entries with no `profiles` field are base items and always apply. Naming a profile adds its entries. `--profile all` applies everything.
- `rwr profiles` walks only the tree it resolves. A profile that exists only in an imported `Common` module is invisible to discovery and to `--profile` validation. The importing entry must repeat it. `Linux/Arch/packages/1-pacman.cue` shows the pattern.
- Profiles by tree:

| Tree | Profiles |
|---|---|
| `arch` | `ai`, `data-drives`, `desktop`, `laptop`, `nvidia`, `printer`, `radeon`, `workspace` |
| `omarchy` | same set, resolved through the Omarchy tree and its imports |
| `animation` | `ai` |
| `work` | `ai` |

- `data-drives` hardcodes one workstation's disk UUIDs. Never enable it on a different machine.
- `workspace` needs `UNRAID_HOST` and `UNRAID_SHARE` in the environment. Neither value is stored here.
- `printer` points at one office printer. Override the address with `PRINTER_IP` and the paper with `PRINTER_MEDIA`.

## Tree notes

### Linux/Arch

The general Arch-family tree. PrismLinux Desktop matches it through `family: arch`. It imports the shared Arch package bases, the Linux dotfiles, and the app configs.

Workstation packages are profile-gated. `desktop` selects the desktop set, `radeon` or `nvidia` selects GPU support, `laptop` handles power management, `cosmic` deploys COSMIC tuning, and `data-drives` adds the workstation mounts. `printer`, `workspace`, and `ai` gate their own stacks. The COSMIC payload is retained for a future return but stays behind `cosmic`.

### Linux/Omarchy

A thin overlay for the opinionated Arch plus Hyprland distro. It imports the shared Arch bases and owns the parts of `~/.config` that Omarchy does not manage. Those are keybinds, workspace helpers, menu extension, Topgrade config, and pinned nvim. The desktop state lives in `configuration/omarchy.cue` and the shared `Common/omarchy` modules. Selecting Omarchy already selects this tree, so it has no profile gate of its own.

### Linux/Animation

An explicitly selected Omarchy build for an NVIDIA animation workstation. It does not install Omarchy. It reuses the Omarchy desktop configuration, shared themes, plugins, and scripts, and adds Blender, OpenToonz, Unreal Engine, CUDA, and media tooling. The production packages are unprofiled and only the AI runtime is gated behind `ai`. DaVinci Resolve and bibisco CE are documented manual installs, not provisioned packages.

### Linux/Work

The office Lenovo. It is deliberately self-contained in some places. Package sets, dotfiles, fish config, and the Omarchy payload are copied into the tree rather than imported from `Common`. The personal base carries gaming, media, VPN, and personal identity content that must not reach the work machine.

The work Git identity is the machine identity. `RWR_WORKGITNAME` and `RWR_WORKGITEMAIL` are required, and `RWR_WORKGITKEY` is optional. `git-identity-guard.sh` stops the run when the required pair is missing. Validation passes without them.

It carries fleet guards (`luks-audit.sh`, `ssh-passphrase-guard.sh`, `ufw-hardening.sh`, `git-identity-guard.sh`) and excludes credentials entirely. The `ai` profile gates Ollama, llama.cpp, and the Basalt build from source.

### Linux/Debian and Linux/Ubuntu

Intentional duplicates. The split lives only in `manifest.cue` (`distro: debian` versus `distro: ubuntu`). A change to one belongs in the other. Both are thin selectors over `Common/packages/debian` and the shared Debian scripts.

### Linux/PopOS and Linux/OpenMandriva

Independent trees with their own package, repository, and script files. They do not share the Debian payload.

### macOS

Brew and Cargo package managers. `macos_defaults` handles scalar preferences. Whole plists and the Dock tile list are handled by scripts because the `defaults` tool writes one scalar per entry.

A plist copied straight into `~/Library/Preferences` is ignored or overwritten by `cfprefsd`. Whole plists are staged in `~/.local/share/rwr/preferences/` and imported by `scripts/preferences.cue`. The Dock script curates tiles rather than replacing the Dock array.

macOS has no `ssh_keys` module. The key is created in `bootstrap.cue`.

### Windows

No `users` processor, so no user shaping. Directories omit owner and group because os/user and os.Chown do not work as they do on Unix. Packages must name an explicit `package_manager`, because rwr's Windows default is winget and this tree installs Chocolatey or Scoop instead.

## Editing conventions

- Shared behavior lives once in `Common/`. Do not fork a shared file into a tree unless that tree is deliberately self-contained (`Work`, `PopOS`, `OpenMandriva`, `macOS`, `Windows`).
- Before changing a shared module, find its importers with `grep -rn "Common/<path>"`. Change every affected tree or none.
- When trees duplicate payload on purpose, update both. The CUE comments name the duplicates.
- Package files use numeric prefixes (`1-pacman.cue`, `2-aur.cue`) so walk order keeps repo packages ahead of AUR builds. Keep the convention when adding a package file.
- Package `remove` entries fail when the target is absent (pacman `-R`), which turns every later run into a failure. Existing code uses purge scripts instead (`Linux/Arch/scripts/purge-defaults.sh`). Follow that pattern for removals.
- A script that must run both unprivileged and elevated is split into two entries. `elevated: true` runs through sudo. Keep the two entries visible, as `Common/scripts/no-dictation.cue` does.
- Shell scripts are bash with `set -euo pipefail`. They are idempotent, skip absent hardware or packages quietly, and report real failures loudly. Comments explain why.
- The CUE files use two accepted styles: quoted JSON-ish and native CUE. Match the file. Comments are heavy on purpose and record decisions, regressions, and hardware constraints. Preserve them when editing.
- Commit subjects are plain imperative sentences, often scoped: `Work tree: ...`, `Hyprland: ...`, `fish: ...`. There is no Conventional Commits convention.
- Agent state under `.crush/` is local and self-ignored. Do not commit it.

## Security

- No private keys, vault items, tokens, or work identity are stored in this repository. SSH keys are generated at run time. GPG material lives in Bitwarden and is restored only by an explicit credentials run.
- The personal GitHub key uses `no_passphrase: true`. Work's key omits it and pins `interactive: true`, so even a non-interactive run cannot mint an unencrypted key.
- Ordinary runs exclude credentials. Use `rwr run credentials --profile bitwarden`, `--profile bitwarden-setup`, or `--profile gpg-backup` only when that is the task.
- Never commit a secret, a real work address, or another machine's disk UUIDs. Machine-specific values belong in environment variables or stay documented as deliberately machine-local.

## Verification checklist

1. Identify every tree affected by the shared file or duplicate.
2. Run `rwr validate <tree> --blueprints` for each affected tree, or `rwr validate . --blueprints` for the whole repository.
3. Dry-run the relevant processor or tree with `--dry-run`.
4. If profile gating changed, run `rwr profiles --config-name <tree>` and confirm the entries appear under the right profile.
5. Update `README.md` or the tree README when behavior or rationale changes.
6. Run `red-pen-lint` on any Markdown you edited.

There is no CI, no build step, and no repository-wide test command for the blueprints. Validation is the gate.
