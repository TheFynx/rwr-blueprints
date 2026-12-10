#!/usr/bin/env bash
# Build Basalt from source at the reviewed commit. Runs as the login user,
# under nice, with four threads left for the desktop. Idempotent: a checkout
# already at the pin is rebuilt in place, and the venv is reused.
set -euo pipefail

PREFIX="${BASALT_PREFIX:-$HOME/git/public/basalt}"
PIN="1ceae23cc41ac90475613335baf92593897d442e"
MODELS="${BASALT_MODELS:-qwen4exp;inkling2}"
REPO="https://github.com/jesdga95/basalt.git"
PYTHON="${BASALT_PYTHON:-python}"
NPROC="$(nproc)"
JOBS="${BASALT_JOBS:-$(( NPROC > 4 ? NPROC - 4 : 1 ))}"

say() { printf 'basalt: %s\n' "$*"; }
die() { printf 'basalt: %s\n' "$*" >&2; exit 1; }

run_quiet() {
	if command -v ionice >/dev/null 2>&1; then
		nice -n 10 ionice -c3 "$@"
	else
		nice -n 10 "$@"
	fi
}

for cmd in git cmake ninja nvidia-smi; do
	command -v "$cmd" >/dev/null 2>&1 || die "missing $cmd; run rwr all --profile ai"
done
command -v "$PYTHON" >/dev/null 2>&1 || die "missing $PYTHON; run rwr all --profile ai"
[ -x /opt/cuda/bin/nvcc ] || command -v nvcc >/dev/null 2>&1 || die "missing nvcc; install cuda"

gpu="$(nvidia-smi --query-gpu=name,driver_version,compute_cap,memory.total --format=csv,noheader | head -1)"
say "GPU: $gpu"
case "$gpu" in
	*12.0*) ;;
	*) die "compute capability 12.0 is not reported; Basalt needs sm_120" ;;
esac

driver="${gpu#*, }"
driver="${driver%%,*}"
major="${driver%%.*}"
rest="${driver#*.}"
minor="${rest%%.*}"
if [ "$major" -lt 580 ]; then
	die "driver $driver is older than 580; update the NVIDIA driver first"
fi
if [ "$major" -eq 615 ] && [ "$minor" -lt 71 ]; then
	die "driver $driver has the 615 reply-loop bug; update to 615.71.09 or newer"
fi

ac=0
for p in /sys/class/power_supply/*/online; do
	[ -r "$p" ] || continue
	[ "$(cat "$p")" = 1 ] && ac=1
done
[ "$ac" = 1 ] || die "not on AC power; plug in before building"

if command -v powerprofilesctl >/dev/null 2>&1; then
	say "power profile: $(powerprofilesctl get 2>/dev/null || echo unknown)"
fi

if [ -e "$PREFIX" ] && [ ! -d "$PREFIX/.git" ]; then
	die "$PREFIX exists but is not a git checkout; move it first"
fi
if [ ! -d "$PREFIX/.git" ]; then
	say "cloning $REPO into $PREFIX"
	mkdir -p "$(dirname "$PREFIX")"
	git clone "$REPO" "$PREFIX"
fi
if [ -n "$(git -C "$PREFIX" status --porcelain --untracked-files=no)" ]; then
	die "$PREFIX has local changes; commit or clean them first"
fi
if [ "$(git -C "$PREFIX" rev-parse HEAD)" != "$PIN" ]; then
	say "checking out $PIN"
	git -C "$PREFIX" fetch --quiet origin "$PIN" 2>/dev/null || git -C "$PREFIX" fetch --quiet origin
	git -C "$PREFIX" checkout --quiet --detach "$PIN"
fi

if [ -r /etc/profile.d/cuda.sh ]; then
	# shellcheck disable=SC1091
	. /etc/profile.d/cuda.sh
fi

cuda_args=()
if ! command -v nvcc >/dev/null 2>&1 && [ -x /opt/cuda/bin/nvcc ]; then
	cuda_args+=(-DCMAKE_CUDA_COMPILER=/opt/cuda/bin/nvcc)
fi
if [ -n "${NVCC_CCBIN:-}" ]; then
	cuda_args+=(-DCMAKE_CUDA_HOST_COMPILER="$NVCC_CCBIN")
fi

if [ -f "$PREFIX/build/CMakeCache.txt" ] && ! grep -q '^CMAKE_GENERATOR:INTERNAL=Ninja$' "$PREFIX/build/CMakeCache.txt"; then
	die "$PREFIX/build was configured with another generator; remove it and rerun"
fi

say "configuring $MODELS with $JOBS build threads"
run_quiet cmake -S "$PREFIX" -B "$PREFIX/build" -G Ninja \
	-DCMAKE_BUILD_TYPE=Release \
	"-DBASALT_MODELS=$MODELS" \
	"${cuda_args[@]}"

say "building"
run_quiet cmake --build "$PREFIX/build" -j "$JOBS"

[ -x "$PREFIX/bin/basalt" ] || die "build did not produce bin/basalt"

if [ ! -x "$PREFIX/.venv/bin/python" ]; then
	say "creating the Python venv"
	"$PYTHON" -m venv "$PREFIX/.venv"
fi
say "installing Python requirements"
run_quiet "$PREFIX/.venv/bin/pip" install --quiet --upgrade pip
run_quiet "$PREFIX/.venv/bin/pip" install --quiet -r "$PREFIX/requirements.txt" huggingface_hub gguf

say "ready: $PREFIX/bin/basalt"
