#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
export MACOSX_DEPLOYMENT_TARGET=13.0
export CARGO_TARGET_DIR="$PWD/target"
[[ $# -ge 1 ]] || { printf 'Usage: bash bench/run.sh OUTPUT_DIRECTORY [--no-media] [--quick]\n' >&2; exit 2; }
output="$1"
shift
mkdir -p "$output"
output="$(cd -- "$output" && pwd -P)"
mkdir -p -- "$HOME/.hermes/cache/scratch"
build="$(mktemp -d "$HOME/.hermes/cache/scratch/brown-usage.XXXXXX")"
trap 'rm -rf -- "$build"' EXIT
app="$build/Nois Usage Probe.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cargo build --release --offline --locked
/usr/bin/xcrun --sdk macosx clang -arch "$(uname -m)" -fobjc-arc -fblocks -Os -Wall -Wextra -Werror \
    -mmacosx-version-min="$MACOSX_DEPLOYMENT_TARGET" -Wl,-dead_strip,-exported_symbol,_main \
    -framework AppKit -framework AVFoundation -framework Carbon -framework MediaPlayer -framework ServiceManagement \
    bench/usage.m target/release/libbrown_noise_core.a -o "$app/Contents/MacOS/NoisUsage"
cp macos/Info.plist "$app/Contents/Info.plist"
/usr/bin/plutil -replace CFBundleExecutable -string NoisUsage "$app/Contents/Info.plist"
/usr/bin/plutil -replace CFBundleIdentifier -string local.bswiderski.nois.usage "$app/Contents/Info.plist"
/usr/bin/plutil -replace CFBundleName -string 'Nois Usage Probe' "$app/Contents/Info.plist"
cp 'dist/Nois.app/Contents/Resources/Nois.icns' "$app/Contents/Resources/"
/usr/bin/codesign --sign - --timestamp=none "$app"
/usr/bin/codesign --verify --strict "$app"
if ! "$app/Contents/MacOS/NoisUsage" "$@" >"$output/usage.csv" 2>"$output/run.log"; then
    printf 'Usage probe failed; see %s/run.log\n' "$output" >&2
    /usr/bin/grep '^BENCH' "$output/run.log" >&2 || true
    exit 1
fi
/usr/bin/grep '^BENCH' "$output/run.log"
