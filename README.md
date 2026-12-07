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
│   │                      # shared files (files/dot-config, dot-local) + scripts
│   └── omarchy/themes/    # shared desktop themes, wallpapers, fonts and hooks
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

# Check a tree without applying:
rwr validate --blueprints Arch
```

Fresh machine, one command: rwr's installer installs the binary over the
manifest's configuration picker, then hands over to
`rwr all --init-file ...` as the invoking user. Add `--config-name work` to
skip the picker. Or use this repo's `setup.sh`. It installs rwr if missing,
asks which machine the run is for, and collects that run's variables up
front. The work git identity defaults and optional GPG key generation ride
along. It then opens the same picker:
identity defaults, optional GPG key generation) and then opens the same
picker:

```bash
./setup.sh
# or fresh: bash <(curl -fsSL https://raw.githubusercontent.com/TheFynx/rwr-blueprints/master/setup.sh)
```

### Username

The account the users blueprints shape defaults to `levi`, declared as
`variables.userDefined.USERNAME` in every tree's init file. On a machine with
a different username, run as that user and override the default:

```bash
RWR_USERNAME=bob rwr all --init-file <repo>
```

The environment variable lands in `{{ .UserDefined.USERNAME }}` and beats the
init-file default. Templates referencing `{{ .User.home }}`, `{{ .User.username }}`
(owner/group in the bootstraps) already follow the invoking user. Machine-specific
extras (Cosmic wallpaper paths, PopOS gsettings entries) still carry literal
`/home/levi/` paths and are not overridden.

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
| `ai`         | local AI tools: brew ollama + gemini-cli, ollama service and the qwen3.8:27b-mlx pull (macOS), ollama-rocm (Arch), plus Crush's client config (`Common/crush/crushrc`: home AI server over Tailscale MagicDNS + Ollama Cloud via `$OLLAMA_API_KEY`) and the `crush-bin` AUR package |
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
path is direct at home and tunnelled away; Tailscale must be running. It
installs `cifs-utils` and leaves `$HOME` alone apart from the one symlink.
Set `UNRAID_HOST` and `UNRAID_SHARE` in the environment; neither is stored in
this repo. `UNRAID_MOUNT` and `UNRAID_WORKSPACE` default to `/mnt/dropbox` and
`workspace`. The share is SMB Public, hence `guest`; a secured share takes
`credentials=/etc/samba/credentials` in place of `guest`.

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

The overlay has no profile gate: selecting Omarchy already chooses it, so
`--profile desktop,laptop,nvidia` also installs the repaired keybindings.

| Keys | Action |
|------|--------|
| `Ctrl+Alt+Left/Right` | Cycle through the Workspace Switcher range |
| `Ctrl+Alt+Up/Down` | Open Exposé / Workspace Switcher |
| `Ctrl+Alt+Shift+Left/Right` | Move window to adjacent workspace and follow |
| `Super+Ctrl+arrows` | Directional tile swap |
| `Super+Ctrl+numpad 4/6/8/2` | Directional tile swap, either Num Lock state |
| `Super+Ctrl+numpad 7/9/1/3` | Tile window in a corner, either Num Lock state |

[Common/omarchy/themes](Common/omarchy/themes/README.md) owns all desktop themes
and their shared integration for both Omarchy and Animation. Midgar Mako
retains its complete theme and 14 Real-ESRGAN-upscaled wallpapers. Minecraft
adds Deepstone (the default), Nether, and End. Those three add four shared
4K wallpapers, GTK/Qt palettes, pixel icons, and an inventory lock design,
plus a menu logo and centered Creeper branding. The Minecraft wallpapers,
font and hooks are stored once instead of repeated per build or palette.
Midgar includes no screensaver. Every apply runs `retire-midgar-screensaver.sh`,
which removes a leftover launcher, a `levi.idle` clone, a branding hook, or
a theme copy, and otherwise changes nothing.

The shared appearance configuration activates Minecraft Deepstone. The
desktop selects Brave, Ghostty, and VS Code as default browser, terminal,
and editor. It installs and configures Exposé, Workspace Switcher, and Lock
Screen Explorer while retaining Omarchy's stock workspace and idle plugins.
Idle uses a 300-second screensaver timer and a 360-second lock timer. No
custom idle clone and no complete `shell.json` copy is maintained.

The app dock is kept off by `Common/scripts/omarchy-dock.sh`, shared by the
Omarchy, Animation, and Work trees. It writes `dock.visibility = "off"` into
`shell.json` (the same direct convergence `laptop-idle.sh` uses for timers),
seeding the installed default on a fresh machine and leaving an already-off
dock untouched.

Hyprland uses a software cursor. It puts the pointer back when the
screensaver window closes, or when the machine resumes. Omarchy's screensaver
hides the pointer, and suspend drops the hardware cursor.

The `ssh_keys` processor runs first on every provisioning pass, creates
`~/.ssh/git` if missing, and uploads its public key through RWR's GitHub
authentication prompt. An existing private key is reused. An old bootstrap
marker cannot skip GitHub enrollment.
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
It appears as `animation` in the manifest picker alongside `omarchy`.
Headless runs keep `omarchy` as the default unless `--config-name animation` is supplied.

### nvim / AstroNvim

AstroNvim is pinned, not rolling: `Arch/scripts/nvim.sh` checks
`~/.config/nvim` out at a fixed template commit, and
`Arch/files/src/.config/nvim/lazy-lock.json` pins every plugin. To update:
bump `PINNED` in `nvim.sh`, regenerate the lock from a sandboxed
`HOME`/`XDG_*` tree (headless `nvim +Lazy! sync +qa`), and commit both.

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

### nvim / AstroNvim

AstroNvim is pinned, not rolling: `Arch/scripts/nvim.sh` checks
`~/.config/nvim` out at a fixed template commit, and
`Arch/files/src/.config/nvim/lazy-lock.json` pins every plugin. To update:
bump `PINNED` in `nvim.sh`, regenerate the lock from a sandboxed
`HOME`/`XDG_*` tree (headless `nvim +Lazy! sync +qa`), and commit both.

## Features

- Dotfiles (`.bashrc`, `.gitconfig`, `.aliases`, etc.)
- Package lists for different distros
- SSH configs
- Git configuration with GPG signing
- Wallpaper collection

### Personal CLI

`~/git/thefynx/cli` is the independent Go project for the `fynx`
executable. Every Linux tree installs it through
`Common/tools/fynx.cue`. Provisioning clones a missing checkout from
git@github.com:TheFynx/cli. The ssh_keys stage deploys `~/.ssh/git`
before scripts run, so the SSH URL works unattended. An existing
checkout is left untouched. Provisioning prints a notice when the
checkout is behind `origin/master`, then `build.sh` runs. Arch builds
get the Go toolchain from their package bases. Engine setup for
wallpaper upscaling stays on-demand. `fynx assets setup` downloads
pinned Real-ESRGAN binaries and needs a Vulkan loader. It is not part
of ordinary provisioning.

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
