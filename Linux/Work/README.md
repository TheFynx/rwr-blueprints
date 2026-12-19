# Work laptop (the office Lenovo, Omarchy)

The office-machine tree. On an Omarchy install, select it with
`--config-name work` on the `rwr-blueprints` manifest. It sits beside
`Omarchy` and `Animation` in `manifest.cue` and reuses the shared `Common/`
base. No forks of content that lives once already.

## What this tree is

- Packages, kept minimal. The approved work stack from the email. Some names
  differ because upstream moved:
  - The email names `opencode`. Use Omarchy's `opencode` package (v2.x).
    The AUR `opencode-bin` package is stale at 1.x and is not used.
  - `brave-origin-bin`, `visual-studio-code-bin` and `crush-bin` (Charm's
    terminal coding agent) are in Omarchy's repo now, so they install through
    pacman rather than AUR. `crush-bin` was added by decision and is not in
    the email.
  - `llama.cpp` exists in neither the official repos nor as a plain AUR
    package. Only `-git` variants exist. This machine is NVIDIA, so the
    pick is `llama.cpp-cuda-git` plus `ollama-cuda`. Both stay off until a
    run names `--profile ai`.
- AUR is limited to `spotify-soloist-bin`, `tfenv` and the `ai`-gated
  `llama.cpp-cuda-git`. The Soloist recipe downloads Spotify's official
  headless-player tarball from Spotify's CDN. `tfenv` is the Terraform version
  manager. The llama.cpp recipe stays pinned to the reviewed `-git` family
  described below.
- Local AI only, no hosted keys. Ollama runs locally. The aur-sleuth audit
  backend points at `http://localhost:11434/v1` with model
  `flint-1.1:40B-a2b-q4_K_M`, one job at a time, audit failures non-fatal.
  Nothing here configures a hosted API. Ollama Cloud stays a manual step for
  personal machines only.
- Flint 1.1 replaced the 8B model in the audit for speed. It runs about 30
  tokens per second on this GPU, where the 8B model managed 10. The tradeoff is
  a weaker audit: flint lets more through, and `AUDIT_FAILURE_FATAL=false`
  already keeps an audit miss from stopping an install. Import the model with
  `ollama create` from its GGUF, or `ollama pull` if the tag is published.
  Match the tag to `ollama list` before changing it, because ollama normalises
  model names and the script rewrites the config to whatever the tree says.
- No work identity in the repo. The work git identity is passed at run time
  as `RWR_*` variables. Nothing to leak. Nothing to rotate in git.
- Updates stay boring on purpose. There is no approved-software list: Fleet
  inventories everything. This tree installs nothing exotic and adds exactly
  one non-distro repo, aurguard's signed repo.

## Fleet requirements and how they are checked

| Check | Where in the tree |
|---|---|
| Full disk encryption at install | Installer decision, done by hand. `scripts/luks-audit.sh` re-verifies on every pass: root must sit on LUKS, or the run fails loudly |
| Every SSH key passphrase-protected | `ssh_keys/work.cue` omits `no_passphrase` on purpose, so ssh-keygen prompts (interactive default). The entry pins `interactive: true`, so even a non-interactive run cannot mint an unencrypted key. `scripts/ssh-passphrase-guard.sh` re-checks every key in `~/.ssh` each pass |
| Password-protected lock, 30 min or less | `configuration/omarchy.cue` sets `idle: {screensaver: 1500, lock: 1800}`. Lock-explorer replaces the stock lock service but cannot end a lock: only the PAM-backed password, fingerprint, face, or FIDO2 field does. Blanking the display after lock never loosens it |
| ufw enabled | `scripts/ufw-hardening.sh` sets deny-in, allow-out, allow-routed and enables ufw. Idempotent. `services/services.cue` enables and starts the `ufw` unit. Docker stays reachable: ufw filters host INPUT, Docker uses its own FORWARD chains, and allow-routed keeps those flowing |
| Work identity present for a run | `scripts/git-identity-guard.sh` requires `RWR_WORKGITNAME` and `RWR_WORKGITEMAIL`. It also validates the optional `RWR_WORKGITKEY` fingerprint shape before the files stage deploys anything |

## Deliberately NOT in this tree

- No work identity. No work name, email, GPG fingerprint, or signing key
  in the tree anywhere. `~/.gitconfig` itself is the template filled at run
  time, and a run without the required variables fails loudly. This machine
  IS the work machine, so the whole git identity is the work identity.
- Nothing installs or configures Fleet, 1Password, or Bitwarden. Those are
  post-onboarding steps, done by hand (see below).
- Gaming: steam, protontricks, protonup-qt, gameconqueror, pince, and the
  wine and steam fish functions. Capture and networking: tailscale,
  bandwhich, and the sniff and httpdump aliases.
- Also: virtualbox and personal media and hobby apps. The `data-drives` and
  `printer` profiles. The `radeon` and `cosmic` profiles. The Bitwarden
  `personal-vault` credentials flow. The clones of `FynxLabs/rwr` and the
  blueprint repo as git blueprints. The `TheFynx/cli` (`fynx`) build.
  Also: `DOCKER_CONTENT_TRUST=0`, and the `no_passphrase` personal-GitHub
  SSH key.
- No GPU driver packages. Omarchy owns its own GPU stack. rwr only adds the
  AI runtime variants under `ai`, at the application level, with no kernel
  modules.
- The personal lid and sleep-key ignores from `--profile laptop` are not
  carried over. On the work laptop, lid close and the sleep key keep the
  distro defaults, and locking stays with the 30-minute idle timer.

## Profiles

Both profiles are opt-in. A plain `rwr all` run applies neither.

| Profile | What it gates |
|---|---|
| `ai` | `ollama-cuda` (pacman), `llama.cpp-cuda-git` (AUR), and Basalt built from source. Opt-in: a plain `rwr all` run installs none of them. crush auto-discovers a local ollama when one is running |
| `workspace` | `cifs-utils` (pacman) plus the shared workspace scripts. The Unraid share mounts over SMB through Tailscale at `/mnt/dropbox` as a systemd automount, and `~/workspace` links to its `workspace` folder. Off the tailnet the mount stays on demand, and the link is not created until the share answers. Set `UNRAID_HOST` and `UNRAID_SHARE` in the environment. `UNRAID_MOUNT` and `UNRAID_WORKSPACE` default to `/mnt/dropbox` and `workspace`. Neither value is stored in this repo |

## Basalt (ai profile)

The `ai` profile also builds Basalt, a CUDA inference server for the work
laptop's RTX PRO 1000 Blackwell. It is opt-in: a plain `rwr all` run installs
neither the packages nor the build.

The tree installs `cuda`, `cmake`, `ninja`, `python`, `ffmpeg`, and `curl`,
then runs `basalt-build.sh`. The CUDA and build packages install before the
AUR stage, so `llama.cpp-cuda-git` has `nvcc`, `cmake`, and `ninja`. The script
pins the reviewed commit
`1ceae23cc41ac90475613335baf92593897d442e`. It builds the `qwen4exp` and
`inkling2` architectures, creates the Python venv, and installs the runtime
requirements plus `huggingface_hub` and `gguf`. It runs under `nice` with four
threads left for the desktop and warns on battery. The build prefers
`python3.12` or `python3.13` and falls back to `python`. Set `BASALT_PYTHON`
to override it if the pinned requirements do not install.

Models are not downloaded by the profile. `basalt-model` handles a download,
a GGUF or checkpoint conversion, an inspection, and checksums:

```bash
basalt-model download REPO FILE.basalt --name qwen4-uncensored --revision SHA --sha256 HEX
basalt-model convert --gguf MODEL.gguf --name qwen4-uncensored
basalt-model convert --checkpoint DIR --name inkling2-uncensored
basalt-model inspect MODEL.gguf
basalt-model list
```

The config expects `models/qwen4-uncensored.basalt` and
`models/inkling2-uncensored.basalt`. Only one model is loaded at a time, so
the two packs do not both take memory. Both uncensored models must match the
supported architectures. Qwen4 must be Qwen4-35B-A3B for `qwen4exp`. Inkling
must be Inkling 2 Mini at 24 layers, 2304 wide, 128 experts for `inkling2`.
Check the GGUF keys before converting. A different architecture or size does
not load.

A GGUF conversion defaults to `--no-vision`. Pass `--mmproj FILE` if the model
has a vision projector. Converted packs are slower than the official
`.basalt` files. That is expected.

Run one conversion at a time. A conversion can take a lot of RAM.

This is a work machine. Confirm the model license and the Fleet policy before
using an uncensored pack on work data.

The server starts on demand, not at login:

```bash
basalt-start
basalt-status
basalt-stop
```

Enable it at login with `systemctl --user enable basalt.service` if you want
that.

`basalt.service` is a systemd user unit with a hard budget. It sets 60 GiB
high, 70 GiB maximum, no swap, and 75 percent CPU. I/O weight is low, and
`OOMPolicy=stop`.
`ram-reserve-mib` is 16 GiB. `basalt-serve` refuses to start on battery or
with less than 24 GiB available, and checks for another CUDA process. The
config starts lazy and unloads after 15 minutes idle, so the model costs no
memory until a request arrives and gives it back afterwards. Basalt still
reserves the expert cache at load, not per request. The config caps that
reservation at 32 GiB and keeps 16 GiB free. Set `mmap-experts` to `true` in
the engine block if you want the experts demand-paged from disk instead. The
first rounds are slower.

Gated Hugging Face repos need a login once:

```bash
~/git/public/basalt/.venv/bin/hf auth login
```

The token stays in `~/.cache/huggingface/`, never in this repo. For a model
that is already local, convert it directly and skip the download.

Ollama, llama.cpp, and Basalt cannot all hold the 8 GiB GPU. Stop the others
before starting Basalt if VRAM is short. The service caps memory but not
memory bandwidth, so heavy prefill can still make the desktop lag. Keep
`max-context` at 32768 unless the machine stays responsive.

The build expects the NVIDIA driver R580 or newer and builds for sm_120. It
warns if `nvidia-smi` does not report compute capability 12.0. The script
reads `NVCC_CCBIN` from `/etc/profile.d/cuda.sh` and passes it only when it is
set. It reads the value instead of sourcing the file, because that drop-in
calls the `append_path` helper from `/etc/profile`, which no later shell has.

If the engine logs that page-locking stopped short, raise the user's memlock
limit with a `user@.service` drop-in that sets `LimitMEMLOCK=infinity`, then
log in again.

## Work git identity: run-time variables

`~/.gitconfig` on the work machine *is* the work identity. No per-directory
switching, no includeIf, no separate file. This is a work machine, so
every commit from it is the work identity. The template is rendered from
run-time variables:

| Variable | Required | Effect |
|---|---|---|
| `RWR_WORKGITNAME` | yes | `[user] name` in work directories |
| `RWR_WORKGITEMAIL` | yes | `[user] email` in work directories |
| `RWR_WORKGITKEY` | optional | Work GPG fingerprint. When set, rwr writes `signingkey` and turns on `[commit] gpgsign`. When absent, signing stays explicitly off |

Mechanism: any `RWR_`-prefixed env var lands in `.UserDefined`. The template
references `RWR_WORKGITNAME`/`RWR_WORKGITEMAIL` directly, so a run without
them cannot produce a half-rendered `~/.gitconfig`. `git-identity-guard.sh`
also runs before the files stage and stops the run with instructions when the
required two are missing. Validate passes regardless.

A full run:

```bash
RWR_USERNAME=levi \
RWR_WORKGITNAME='Levi Smith' \
RWR_WORKGITEMAIL='you@work' \
RWR_WORKGITKEY='<40-char hex fingerprint, once the work key exists>' \
rwr all --init-file ./manifest.cue --config-name work
```

Re-runs with the same variables regenerate `~/.gitconfig`. Hand edits
between runs get overwritten. Keep nothing personal in it.

## Work GPG key (after onboarding, outside rwr)

Until `RWR_WORKGITKEY` is passed, work commits are unsigned. Either adjust
the existing key or cut a new one. Then pass the fingerprint at run time.

New key for the work email:

```bash
gpg --full-gen-key        # choose ed25519; name + WORK email + sign-only usage
gpg --list-keys --with-colons | awk -F: '/^fpr/ {print $10; exit}'
gpg --armor --export <NEW-FPR>
```

Add the work UID to the existing key:

```bash
gpg --edit-key 4B01A781536D3A8A05D65E63E5A290E73B0C6040
#   adduid          Real name + WORK email
#   uid N           select the new UID
#   primary         make it the primary identity
#   save
```

The fingerprint stays the same. The key did not change, only its identities.

Remove superseded work UIDs later, once the new email and key exist:

```bash
gpg --edit-key <KEY>
#   uid N       select the old work UID
#   deluid      removes the UID, not the key material
#   save
gpg --send-keys <KEY>   # and rotate the published copy wherever it lives
```

Wire-up after the key exists:

```bash
gpg --list-keys --with-colons | awk -F: '/^fpr/ {print $10; exit}'
# re-run rwr with RWR_WORKGITKEY=<fpr>: this regenerates ~/.gitconfig
# with signingkey set and [commit] gpgsign = true
git commit --dry-run -S   # verify the work identity signs
```

## Firewall: the posture and the `ufw-work` helper

Default posture (set by the rwr run, not by hand): deny inbound, allow
outbound, allow routed. Nothing on this machine accepts unsolicited
traffic, and video calls (Zoom, Meet, Teams, huddles) work because they dial
out. No port allowances are needed. Docker works because allow-routed covers
its FORWARD chain. Containers are not reachable inbound unless you publish
ports.

When you need to open something temporarily, use `ufw-work` (installed to
`~/.local/bin/`):

```bash
ufw-work status            # what is open right now
ufw-work allow 8080/tcp    # open a port
ufw-work deny 8080/tcp     # close it again
ufw-work reset             # drop every custom rule, back to the baseline
```

Rule of thumb: the baseline exists so nothing listens by default. Opening
one port is fine. Close it when done, or run `ufw-work reset` when in doubt.
Publishing a docker port to the LAN (`-p 8080:8080`) bypasses the baseline
entirely. That is a Docker feature, not a firewall hole you asked rwr for.

## Post-onboarding (by hand, NOT in rwr)

1. Fleet agent. Package and steps come from the company Notion.
2. 1Password. Company install.
3. Google account. Browser login in brave-origin.
4. GitHub access. Add `~/.ssh/work.pub` to the work GitHub account. rwr does
   not enroll it anywhere. The personal account must not get it.
5. Work GPG key. Option A or B above, then a re-run with `RWR_WORKGITKEY` to
   switch signing on.
6. Ollama sign-in or API key. See the AI keys section below.

## Crush (terminal coding agent)

Installed as `crush-bin` from Omarchy's repo. Local-first and
keyless against a running ollama. No crush config is required for the
default path: crush auto-discovers local ollama models on
`localhost:11434`. Sessions start fresh per working directory. Run `crush -C`
to continue the most recent one, or `crush -s <id>` to resume a named
session.

Audit trail: every session and every message carries `created_at`,
`updated_at`, and, for agent turns, `finished_at` timestamps in its local
SQLite store. Timestamps are unix seconds with one-second resolution, not
milliseconds. Third-party parsers often get that wrong. Reading what ran
when:

```bash
sqlite3 ~/.crush/*.db \
  "SELECT id, title, datetime(updated_at, 'unixepoch', 'localtime') AS last_active,
          message_count, cost
   FROM sessions ORDER BY updated_at DESC LIMIT 10;"
```

The TUI does not paint clocks per message. The database is the record.

When an ollama-cloud key is wanted, do it on personal machines only. The
work policy keeps hosted endpoints off work machines. Crush has no built-in
ollama-cloud provider yet, see charmbracelet/crush issue 3129. It works
through a user-level provider config. Create the key at
`ollama.com/settings/keys`, then export it for fish, stored by fish itself,
not in this repo:

```fish
set -Ux OLLAMA_API_KEY <key>     # fish universal variable, persists locally
```

Point crush at the cloud endpoint by adding a provider in
`~/.config/crush/crush.json`. This tree ships no crush config. The cloud
add is a manual choice for a personal machine:

```json
{
  "$schema": "https://charm.land/crush.json",
  "providers": {
    "ollama-cloud": {
      "name": "Ollama Cloud",
      "type": "openai-compat",
      "base_url": "https://ollama.com/v1/",
      "api_key": "$OLLAMA_API_KEY",
      "auto_discovery": true
    }
  }
}
```

## AI keys: where they live and how to update them

| Tool | Key location | How to update |
|---|---|---|
| ollama (local service) | Server keypair `/usr/share/ollama/.ollama/id_ed25519(.pub)`. Interactive user copy at `~/.ollama/id_ed25519(.pub)` | The local server takes no API key. For ollama cloud models through localhost, run `ollama signin` and restart `ollama.service`. On 401 errors: the running daemon's key in `/usr/share/ollama/.ollama/` is the one linked to the account, not the `~/.ollama` copy from your shell |
| Direct cloud clients (crush ollama-cloud, curl) | env var `OLLAMA_API_KEY`. fish: `set -Ux OLLAMA_API_KEY ...`. bash: `~/.exports` or per-session export | Create or rotate at `ollama.com/settings/keys`, then update the env var. Verify with `echo $OLLAMA_API_KEY` |
| crush ollama-cloud provider | `~/.config/crush/crush.json`, field `api_key: "$OLLAMA_API_KEY"` | The config references the env var. Rotate the key at ollama.com and update the env var. The config file never changes |
| aur-sleuth (provisioned by this tree) | `~/.config/aur-sleuth.conf` | Deliberately the local backend. The `OPENAI_API_KEY = ollama` line is a placeholder, because the local server checks no key. Touch this file only to move the audit backend somewhere else, including removing a hosted key by restoring the placeholder |
| ollama models cache (informational) | `~/.ollama/models` | Size grows with models. Nothing secret lives here |

## Spotify / Soloist

Omarchy's built-in librespot receiver cannot get audio keys on this account
(Spotify's eSDK v1 phase-out). The tree installs `spotify-soloist-bin` and the
user-level `soloist.service` unit, and configures TheFynx Spotify with
`builtInReceiver: "Off"` so local playback goes through Spotify Soloist.

The API key and one Connect pairing are personal and stay manual:

```bash
# Generate a key at https://developer.spotify.com/dashboard/soloist first.
soloist setup-api-key
soloist --device-name "TheFynx Spotify" --pair   # choose it in Spotify on your phone
systemctl --user enable --now soloist.service
```

Re-running the blueprint refreshes the unit and enables the service once a
key exists. Then pick **TheFynx Spotify** in TheFynx Spotify's Devices view.

## Running

Fast track: run `./setup.sh`. On a fresh machine, run
`bash <(curl -fsSL https://raw.githubusercontent.com/TheFynx/rwr-blueprints/master/setup.sh)`.
The script installs rwr if missing, asks what the run is for, and fills the
work identity variables. Defaults are shown, and the GPG key can be
generated in place. Answering `w` also passes `--config-name work` to rwr, so
the work tree runs directly and the manifest picker never opens. Secrets are
never collected. ssh-keygen prompts for the ssh-key passphrase during the
run, and GPG passphrases stay with the agent.

One command from a fresh Omarchy install: install rwr and land on the
manifest's configuration picker. The installer escalates only for the binary
install. rwr then runs as the invoking user, so the home it shapes is yours:

```bash
bash <(curl -sSL https://raw.githubusercontent.com/freehold-digital/rwr/refs/heads/master/install.sh) \
  --init-file TheFynx/rwr-blueprints
```

To skip the picker and run the work tree directly, add `--config-name work`.

Manual equivalents:

```bash
# Validate the tree (no changes; identity vars render empty here, which is fine):
rwr validate Linux/Work --blueprints

# Dry run (needs the work identity like a real run):
RWR_WORKGITNAME='Levi Smith' RWR_WORKGITEMAIL='you@work' \
  rwr all --init-file ./manifest.cue --config-name work --dry-run

# Real run (Omarchy machine, after the encrypted install and first login):
RWR_WORKGITNAME='Levi Smith' RWR_WORKGITEMAIL='you@work' \
  rwr all --init-file ./manifest.cue --config-name work
```

The account shaped is the one running rwr. This tree declares no username
default. rwr lowercases init-file variable keys, so a `USERNAME` entry arrived
as `username`. An uppercase `{{ .UserDefined.USERNAME }}` therefore never
bound, and a bare reference aborted the users stage with `map has no entry for
key "USERNAME"`. This tree's users blueprint targets the invoking account and
keeps the override safe:

```text
{{ if index .UserDefined `USERNAME` }}{{ index .UserDefined `USERNAME` }}{{ else }}{{ .User.username }}{{ end }}
```

`RWR_USERNAME=bob` overrides it when exported. The init file keeps an empty
`variables.userDefined` map.

A run without `RWR_WORKGITNAME` or `RWR_WORKGITEMAIL` fails loudly. Real
runs stop at `scripts/git-identity-guard.sh`. Dry runs stop at the strict
template render. That is the intended behavior: the repo holds no work
identity.

The `git` processor is absent from this tree's init order on purpose. No
personal repos get cloned. The blueprint repo itself is fetched by
`--init-file`.
