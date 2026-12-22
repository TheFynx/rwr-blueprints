# RWR Blueprints

My personal system configuration blueprints for [RWR](https://github.com/fynxlabs/rwr).

## Structure

Everything is CUE. One `manifest.cue` at the root lists a configuration for
each machine shape. `rwr` picks the right one from the detected OS/distro.

```bash
rwr-blueprints/
├── manifest.cue           # one configuration per distro/OS, matched on detection
├── Common/                # shared everywhere: dotfiles, fish, ssh, git, users,
│   │                      # per-family package bases (packages/arch, packages/debian),
│   │                      # shared app configs (files/src/.config) + scripts
│   ├── omarchy/themes/    # shared desktop themes, wallpapers, fonts and hooks
│   └── omarchy/plugins/   # wiring for the plugins in the omarchy-plugins repo
├── Linux/
│   ├── Arch/              # general Arch family (PrismLinux Desktop matches here)
│   ├── Animation/         # explicit Omarchy NVIDIA animation workstation
│   ├── Omarchy/           # opinionated distro: thin overlay, imports Arch bases
│   ├── Work/              # office Lenovo (Omarchy): fleet-driven guards, minimal AUR
│   ├── Debian/            # apt: Common/packages/debian + vendor repos + cargo/go/npm/pipx
│   ├── Ubuntu/            # same tree shape as Debian, distro: ubuntu
│   ├── PopOS/             # Pop!_OS
│   └── OpenMandriva/      # OpenMandriva
├── macOS/                 # macOS
└── Windows/               # Windows
```

Shared things live once in `Common/` and are pulled in per machine with
`import` entries. Payload files (dotfiles, app configs) sit under each
tree's `files/src/` and are not blueprints.

## Usage

```bash
# On any machine: point rwr at the repo, the manifest picks the tree.
rwr all --init-file https://github.com/TheFynx/rwr-blueprints

# Check a tree without applying (path first, then the flag):
rwr validate Linux/Arch --blueprints
```

Fresh machine, one command. rwr's installer installs the binary and opens the
manifest's configuration picker, then hands over to `rwr all --init-file ...`
as the invoking user. Add `--config-name work` to skip the picker. Or use this
repo's `setup.sh`. It installs rwr when missing and asks which machine the run
is for: work, omarchy, animation, or general Arch. It then collects that run's
variables. It always asks for the account the run shapes. A work run also asks
for the git identity and offers to generate a signing key. A personal run asks
for its profiles. Finally it runs the tree you chose with the matching
`--config-name`, so no picker opens.

```bash
./setup.sh
# or fresh: bash <(curl -fsSL https://raw.githubusercontent.com/TheFynx/rwr-blueprints/master/setup.sh)
```

### Username

The account shaped is the one running rwr, and `RWR_USERNAME` overrides it.
`setup.sh` re-execs as the sudo-invoking user and exports `RWR_USERNAME`. Its
prompt defaults to `$USER`, so accepting the default targets the account that
is running it.

No tree declares a username default. rwr reads init files through viper, which
lowercases every key. A `variables.userDefined.USERNAME` entry therefore
arrived as `username` and never bound an uppercase reference. A bare
`{{ .UserDefined.USERNAME }}` then aborted the whole users stage with `map has
no entry for key "USERNAME"`. The users blueprints render this instead:

```text
{{ if index .UserDefined `USERNAME` }}{{ index .UserDefined `USERNAME` }}{{ else }}{{ .User.username }}{{ end }}
```

`index` returns the zero value for a missing key instead of aborting the
stage. The fallback is the invoking account, and an exported `RWR_USERNAME`
still wins:

```bash
RWR_USERNAME=bob rwr all --init-file <repo>
```

Windows declares no user variables. rwr has no users processor there, and the
bootstrap creates its directories as the invoking account.

Templates referencing `{{ .User.home }}`, `{{ .User.username }}`
(owner/group in the bootstraps) already follow the invoking user. Machine-specific
extras (Cosmic wallpaper paths, PopOS gsettings entries) still carry literal
`/home/levi/` paths and are not overridden.

### Templates

rwr templates the raw file text before CUE parses it, so two rules follow. A
template action must not contain a `\"` escape: backquote the key inside the
action, as the users blueprints do. And comments in a blueprint are templated
too, so a comment must not contain template syntax in braces.

### Profiles (Arch workstation)

Profiles gate machine-specific bits. Profiles are **opt-in** in current rwr.
`rwr all` without `--profile` applies only base items (entries with no
`profiles` field). Naming a profile adds its entries on top, and
`--profile all` applies everything. So `ai`-gated items (ollama and friends)
stay off a machine until its run names the profile.

```bash
# Desktop workstation (PrismLinux "Desktop"):
rwr all --profile desktop,radeon,data-drives --init-file <repo>

# Same box plus the local AI stack:
rwr all --profile desktop,radeon,data-drives,ai --init-file <repo>

# Another profile values: nvidia (vendor GPU stack), cosmic (deploy the COSMIC
# desktop tuning), laptop (tlp/powertop).
```

| Profile      | What it gates                                              |
|--------------|------------------------------------------------------------|
| `desktop`    | workstation packages (graphics base, desktop apps)         |
| `radeon`     | AMD GPU stack: vulkan-radeon, radeontop, amdgpu_top        |
| `nvidia`     | NVIDIA GPU stack: nvidia-dkms, nvidia-utils                |
| `ai`         | local AI tools. Brew ollama and gemini-cli on macOS, with the ollama service and the qwen3.8:27b-mlx pull. ollama-rocm on Arch. Crush's client config in `Common/crush/crushrc`: the home AI server over Tailscale MagicDNS, and Ollama Cloud via `$OLLAMA_API_KEY`. The `crush-bin` package (Omarchy repo on Omarchy, AUR on plain Arch). On Work it also builds the Basalt CUDA server and its model tooling |
| `gaming`     | steam, protontricks, protonup-qt-bin, pince-git, and gameconqueror on the Arch and Omarchy trees. Opt-in. Work has no gaming stack |
| `data-drives`| /drives/{home,games,storage} fstab mounts + home symlinks  |
| `cosmic`     | COSMIC desktop config deployment (Cinnamon machine: skip)  |
| `laptop`     | power management (tlp, powertop). Also the Omarchy Framework sleep fixes: logind sleep-key plus clamshell-lid suspend ignores (`30-debug-and-lid.conf`), and shell.json idle and blank convergence |
| `printer`    | CUPS queues for the office Brother MFC-L3780CDW            |
| `workspace`  | Unraid workspace over Tailscale: `cifs-utils`, SMB automount at `/mnt/dropbox`, `~/workspace` link |
`data-drives` hardcodes this machine's drive UUIDs. Never enable it on a
different machine. It mounts the three data disks and symlinks
`Documents Downloads Pictures Videos adhoc backgrounds git` from
`/drives/home/levi/` into `$HOME`.

`workspace` mounts the Unraid share over SMB through Tailscale at
`/mnt/dropbox` with a systemd automount, then links `~/workspace` to its
`workspace` folder. The mount uses the server's Tailscale address, so the same
path is direct at home and tunnelled away. Tailscale must be running. It
installs `cifs-utils` and leaves `$HOME` alone apart from the one symlink.
Set `UNRAID_HOST` and `UNRAID_SHARE` in the environment. Neither is stored in
this repo. `UNRAID_MOUNT` and `UNRAID_WORKSPACE` default to `/mnt/dropbox` and
`workspace`. The share is SMB Public, hence `guest`. A secured share takes
`credentials=/etc/samba/credentials` in place of `guest`.

`Linux/Arch` and `Linux/Omarchy` import the shared workspace scripts and gate
`cifs-utils` on the profile. Work does not use the Unraid workspace. Work's only
profile is `ai`, which gates `ollama-cuda`, `llama.cpp-cuda-git`, and the
Basalt server built from source. See `Linux/Work/README.md` for the build,
model conversion, and resource limits.

`printer` points CUPS at the office Brother MFC-L3780CDW. It installs the
vendor driver (`brother-mfc-l3780cdw`) plus `cups-filters`/`cups-browsed`,
then creates two queues. `Brother-MFC-L3780CDW` uses Brother's own PJL/PCL
filter over the raw port `socket://<ip>:9100` and is the default.
`Brother-MFC-L3780CDW-IPP` uses CUPS's IPP Everywhere driver over
`ipp://<ip>:631/ipp/print`. The script is idempotent and removes queues left
by the printer panel. It skips cleanly when the printer is unreachable.
Re-run it after power-cycling the printer to finish an interrupted setup.

Do not add this printer through the GNOME printer panel. It pairs an IPP
driver with the raw port. That combination sends raw PDF where the printer
expects PJL/PCL, and it prints garbage. Override the address with
`PRINTER_IP=...`. Override the paper size with `PRINTER_MEDIA=...`.

### Omarchy laptop (Framework) sleeps

Three real causes surfaced on the Framework running clamshell on AC, and the
fixes are now part of the Omarchy tree. logind's `HandleSuspendKey` default
(suspend) fires on any sleep-key press. The 2.4G keyboard and mouse
receivers fire phantom presses mid-use, so the machine slept with no idle
event and no lid event in the log. `HandleLidSwitchExternalPower` suspends a
closed lid as soon as the external display goes away. And the lock screen
blanks its display after `blankMs`, which is that exact trigger. Lock,
blank, suspend, every time. Omarchy's own idle timings were reconciled to
values that blank within minutes, no matter what the settings panel said.

`scripts/laptop-power.cue` (`--profile laptop`) carries the machine-specific
half. `laptop-logind.sh` writes
`/etc/systemd/logind.conf.d/30-debug-and-lid.conf` with the sleep-key ignore,
the lid-on-AC ignore, battery lid-close still suspending, and logind debug
left on while the intermittent suspender is watched. It never restarts
`systemd-logind` while a graphical session is live: restarting logind tears
the seat down and the desktop dies with it. A provisioned machine picks the
file up at the next boot. `laptop-idle.sh` converges an already-used
machine's `shell.json` (idle 600/900, lock-explorer `blankMs` 60000) without
hand edits. The corrected timings themselves (screensaver 600, lock 900,
blank 60 s) are declared in `configuration/omarchy.cue`. The lock fires five
minutes after the 10-minute screensaver, and only while the screensaver is
still showing. rwr reconciles every machine to these values, so the
panel-set values and blueprint no longer fight.

### Omarchy (Hyprland)

[Omarchy](https://github.com/omacom-io/omarchy) is DHH's Arch + Hyprland distro.
The Omarchy tree uses RWR's configuration processor for targeted desktop
state. It covers plugins and their settings, shell idle timers, the active
theme, default apps, and a theme hook. Ordinary file blueprints keep the user-owned Hyprland bindings,
workspace and corner-placement helpers, menu extension, and Topgrade config.
Machine-specific monitor settings remain outside this tree.

Activating a theme needs `OMARCHY_THEME_WAIT=1` in the environment. Omarchy
runs the `theme-set` hooks in the background unless the caller is a terminal
or sets that variable. rwr checks each hook result as soon as
`omarchy theme set` returns. Without the variable, the first activation fails
with "theme hook did not report successful execution". `setup.sh` exports it.
The deployed fish function `rwr` sets it on every run, so a fish shell needs
nothing extra. In any other shell, put it in front of the command:

```bash
OMARCHY_THEME_WAIT=1 rwr run configuration --init-file ./manifest.cue --config-name work
```

The overlay has no profile gate: selecting Omarchy already chooses it, so
`--profile desktop,laptop,nvidia` also installs the repaired keybindings.

| Keys | Action |
|------|--------|
| `Ctrl+Alt+Left/Right` | Cycle through the Workspace Switcher range |
| `Ctrl+Alt+Up/Down` | Open Exposé / Workspace Switcher |
| `Ctrl+Alt+Shift+Left/Right` | Move window to adjacent workspace and follow |
| `Super+Ctrl+arrows` | Move window left, right, up, or down |
| `Super+Ctrl+numpad 4/6/8/2` | Move window left, right, up, or down, either Num Lock state |
| `Super+Ctrl+numpad 7/9/1/3` | Tile window in a corner, either Num Lock state |

With two tiled windows, the side keys force a left/right or top/bottom split and
put the active window on the requested side. With three or more tiles, they
swap with the neighbour in that direction. The corner keys work for both.

[Common/omarchy/themes](Common/omarchy/themes/README.md) owns all desktop themes
and their shared integration for Omarchy, Animation, and Work. Midgar Mako
retains its complete theme and 14 Real-ESRGAN-upscaled wallpapers. Minecraft
adds Deepstone, Nether, and End. Those three add four shared
4K wallpapers, GTK/Qt palettes, pixel icons, and an inventory lock design,
plus a menu logo and centered Creeper branding. The Minecraft wallpapers,
font and hooks are stored once instead of repeated per build or palette.
Midgar includes no screensaver. Every apply runs `retire-midgar-screensaver.sh`,
which removes a leftover launcher, a `levi.idle` clone, a branding hook, or
a theme copy, and otherwise changes nothing.

Custom Omarchy plugins live in the sibling
[omarchy-plugins](https://github.com/TheFynx/omarchy-plugins) repository.
`Common/scripts/omarchy-plugins.sh` clones it to
`~/git/thefynx/omarchy-plugins`, and the shared Omarchy configuration installs
its plugin folders into `~/.config/omarchy/plugins/`. The clone is a script
because the repository is SHA-256. rwr's git processor uses go-git v5, which
cannot clone a SHA-256 repository, so the system `git` does it instead.

The shared theme configuration enables `levi.menu` as a clone of
`omarchy.menu` and disables the stock menu. `thefynx.theme-manager` replaces
the stock image picker. `thefynx.security-center` and TheFynx Spotify install
from the shared plugin configuration. Spotify uses `builtInReceiver: "Off"`:
the trees install `spotify-soloist-bin` and a `soloist.service` user unit so
local playback goes through Spotify Soloist instead of librespot. The Soloist
API key and one-time Connect pairing remain manual. See the Work README for
the commands.

The shared appearance configuration activates Eighties Action. The
desktop selects Brave, Ghostty, and VS Code as default browser, terminal,
and editor. It installs and configures Exposé, Workspace Switcher, and Lock
Screen Explorer while retaining Omarchy's stock workspace and idle plugins.
Idle uses a 600-second screensaver timer and a 900-second lock timer, with a
60-second blank. No custom idle clone and no complete `shell.json` copy is
maintained.

The app dock is kept off by `Common/scripts/omarchy-dock.sh`, shared by the
Omarchy, Animation, and Work trees. It writes `dock.visibility = "off"` into
`shell.json`, which is the same direct convergence `laptop-idle.sh` uses for
timers.
seeding the installed default on a fresh machine and leaving an already-off
dock untouched.

Hyprland uses a software cursor. It puts the pointer back when the
screensaver window closes, or when the machine resumes. Omarchy's screensaver
hides the pointer, and suspend drops the hardware cursor.

The `ssh_keys` processor runs first on every pass that has an `ssh_keys`
blueprint: Omarchy, Animation and Work. It creates `~/.ssh/git` if missing and
uploads its public key through RWR's GitHub authentication prompt. An existing
private key is reused. An old bootstrap marker cannot skip GitHub enrollment.
The other trees declare no `ssh_keys` module, so their keys come from the
bootstrap stage. `macOS/init.cue` says so in a comment.
No SSH key or secret is stored in this repository.

Notes learned on real hardware/VM:

- **VirtualBox**: Omarchy needs the graphics controller set to **VBoxVGA**,
  **3D acceleration off**, and **128 MB VRAM**, or Hyprland black-screens after
  login (VMSVGA + 3D is the broken default).
- **Tray**: Omarchy's bar puts tray icons in a hover-to-reveal drawer by
  default. Per-item pinning is the supported fix: right-click the tray
  chevron → Manage → pin.

### Animation workstation

`Linux/Animation` is an explicitly selected Omarchy build with Blender,
OpenToonz, Unreal Engine, FFmpeg, CUDA, and NVIDIA OpenCL, plus drawing,
audio, image-sequence, color-management, and asset/build support. DaVinci
Resolve and bibisco CE are documented as manual installs rather than
provisioned packages, because their AUR recipes need a vendor ZIP staged by
hand. It reuses Common and the Omarchy desktop configuration. Select it directly:

```bash
rwr run all --init-file ./manifest.cue --config-name animation
```

Read [its setup guide](Linux/Animation/README.md) first for the NVIDIA/kernel
assumptions, Unreal repository access, and the manual Resolve/bibisco how-to.
It appears as `animation` in the manifest picker alongside `omarchy` and
`work`. All three carry the `omarchy` distro match. `omarchy` stays the default
for headless runs unless `--config-name animation` (or `work`) is supplied.

### nvim / FynxVim

FynxVim is the branded config on top of a pinned AstroNvim base. It is not
rolling: `Common/scripts/nvim.sh` checks `~/.config/nvim` out at a fixed
template commit, and `Common/files/src/.config/nvim/lazy-lock.json` pins every
plugin. Custom overlay files in `Common/files/src/.config/nvim/` add the
FynxVim dashboard and commands, the Omarchy theme bridge, core options, the
neo-tree sidebar, the remote clipboard bridge, and the local conductro
checkout. To update: bump `PINNED` in `nvim.sh`, regenerate the lock from a
sandboxed `HOME`/`XDG_*` tree (headless `nvim +Lazy! sync +qa`), and commit
both.

## GPG Key Setup

Credential setup runs through RWR's native credentials processor. These
blueprints require that feature and exclude credentials from ordinary
`rwr run all` runs, so machine setup can finish before vault login.

```bash
rwr run all --except credentials
rwr run credentials --profile bitwarden        # restore/configure signing identity
rwr run credentials --profile bitwarden-setup  # optional provider-only setup
rwr run credentials --profile gpg-backup       # explicitly selected backup
```

The trusted `personal-vault` connection uses Bitwarden. Create a Login item
named `gpg-signing` with the signing key's passphrase in its password field.
Restore expects a `private.asc` attachment. Backup exports the existing
local key and uploads the declared public and private attachments, plus a
revocation certificate when present. RWR verifies each replacement by
downloading it before deleting the previous attachment.

The shared [native tasks](Common/credentials/gpg.cue) replace the old GPG
shell scripts. RWR handles installation, login/MFA, and unlock when explicitly
requested. Sessions remain private to the run. No `BW_SESSION` export and no
passphrase exposure to scripts is required. An existing local signing key
avoids vault access during restore. Ownertrust and Git signing are explicit
settings in the restore task.

The expected fingerprint is
`4B01A781536D3A8A05D65E63E5A290E73B0C6040`. The provider, attachment
bindings, passphrase declaration, fingerprint, and native tasks are kept
together in the shared credential blueprint. Update that file at key
rotation.

See [credential setup details](Common/credentials/README.md). Existing vault
items are kept. Migration deletes no vault data and no imported keys.

## Features

- Dotfiles (`.bashrc`, `.gitconfig`, `.aliases`, etc.)
- Package lists for different distros
- SSH configs
- Git configuration with GPG signing
- Wallpaper collection
- No dictation. `Common/scripts/no-dictation.sh` stops, masks, uninstalls and
  deletes Voxtype on every Linux tree, and `macOS/scripts/no-dictation.cue`
  does the same for superwhisper: quit, login item removed, cask uninstalled,
  app data deleted. Both skip a machine that never had them.
- Obsolete packages. `Common/scripts/purge-obsolete.sh` removes `brave-bin` and
  `yaru-icon-theme` on Arch-family trees. Brave Origin is installed from
  `brave-origin-bin`.
- AUR safety. Every Arch-family tree installs `aurbocop` (`aurbo`) from
  `Common/scripts/aurbocop-setup.sh`. It fast-forwards a clean checkout to
  `origin/master`, builds it, installs
  the pacman gate and daily audit, routes yay through `aurbo-makepkg`, and
  enables user notifications. `Common/scripts/cleanup-legacy-aur.sh` removes
  old aurguard and aur-sleuth pieces first. Work adds a two-stage Claude
  Sonnet model review through the local `claude` command.
  The checkout is private and comes over SSH. The script runs git with ssh
  `BatchMode`, so a key that needs a passphrase must be in the agent first
  (`ssh-add`). Without that the clone fails at once with a clear message.
  Before this, the hidden passphrase prompt held the run indefinitely.

### Personal CLI

`~/git/thefynx/cli` is the independent Go project for the `fynx`
executable. The Arch, Omarchy and Animation trees install it through
`Common/tools/fynx.cue`. Provisioning clones a missing checkout from
git@github.com:TheFynx/cli.

`~/.ssh/git` exists before the scripts stage runs either way. A tree with an
`ssh_keys` module deploys it there, and a tree without one declares it in the
bootstrap stage. So the SSH URL works unattended. An existing checkout is left
untouched. Provisioning prints a notice when the checkout is behind
`origin/master`, then `build.sh` runs.

Arch builds get the Go toolchain from their package bases. Engine setup for
wallpaper upscaling stays on-demand. `fynx assets setup` downloads pinned
Real-ESRGAN binaries and needs a Vulkan loader. It is not part of ordinary
provisioning.

### Red Pen

`~/git/thefynx/red-pen` is the writing skill and its linter.
`Common/tools/red-pen.cue`, imported by the same three trees, clones it over
HTTPS and installs both halves.

`SKILL.md` and `references/` are copied to `~/.claude/skills/red-pen/`, the
personal-scope location that Claude Code, OpenCode and Crush read. The linter
is built from the same checkout into `~/.local/bin/red-pen-lint`, so the
binary and the skill never disagree.

Neither half is fatal. Without a Go toolchain the skill still lands, and a
failed build leaves provisioning running. `red-pen-lint file.md` checks a
document, and `red-pen-lint --ticket story ticket.md` checks a ticket. Every
Markdown file in this repo lints clean.

The retired `~/.functions` behaviors are wired to it:

- bash: `Common/linux-dotfiles/.functions` is a thin guarded alias block.
  `dclean`, `fs`, `digga`, `man`, `isup`, `git-check`, and
  `copy_repo_contents` map to fynx commands. Machines without the binary
  get no aliases.
- fish: the same seven names are wrapper functions in
  `Common/fish/functions/`. They delegate to fynx when it exists and fall
  back to the previous inline implementations otherwise. macOS does not
  provision fynx and keeps working unchanged. `copy_repo_contents.fish`
  is new. The wine and steam helpers remain Linux-only.

Two shell bugs died with the old implementations. `isup` reported the
opposite verdict for HTTP 200, and the fish fallback was already fixed.
The `copy_repo_contents` tar step silently re-extracted `cmd/` and
`internal/` under `/` while appending nothing.
