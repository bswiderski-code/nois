#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
if [[ $# != 1 ]]; then
    printf 'Usage: bash bench/render.sh OUTPUT.csv\n' >&2
    exit 2
fi
export MACOSX_DEPLOYMENT_TARGET=13.0
export CARGO_TARGET_DIR="$PWD/target"
cargo build --release --offline --locked
work=$(mktemp -d "${TMPDIR:?}/nois-render.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
xcrun clang -Os -Wall -Wextra -Werror bench/render.c target/release/libbrown_noise_core.a -o "$work/render"
"$work/render" > "$1"
