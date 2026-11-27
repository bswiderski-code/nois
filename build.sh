#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
export MACOSX_DEPLOYMENT_TARGET=13.0
export CARGO_TARGET_DIR="$PWD/target"
case "${1:-}" in
    --universal) architectures=(x86_64 arm64) ;;
    '') architectures=("$(uname -m)") ;;
    *) printf 'Usage: bash build.sh [--universal]\n' >&2; exit 2 ;;
esac
mkdir -p dist
stage="$(mktemp -d "$PWD/dist/.build.XXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
app="$stage/Nois.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$stage/Nois.iconset"
xcrun --sdk macosx clang -fobjc-arc -Os -Wall -Wextra -Werror -framework AppKit macos/icon.m -o "$stage/icon"
"$stage/icon" "$stage/Nois.iconset"
iconutil -c icns "$stage/Nois.iconset" -o "$app/Contents/Resources/Nois.icns"
parts=()
for arch in "${architectures[@]}"; do
    case "$arch" in
        x86_64) target=x86_64-apple-darwin ;;
        arm64) target=aarch64-apple-darwin ;;
        *) printf 'Unsupported Mac architecture: %s\n' "$arch" >&2; exit 1 ;;
    esac
    cargo build --release --offline --locked --target "$target"
    part="$stage/Nois-$arch"
    xcrun --sdk macosx clang -arch "$arch" -fobjc-arc -fblocks -Os -Wall -Wextra -Werror \
        -mmacosx-version-min="$MACOSX_DEPLOYMENT_TARGET" -Wl,-dead_strip,-exported_symbol,_main \
        -framework AppKit -framework AVFoundation -framework Carbon -framework MediaPlayer -framework ServiceManagement \
        macos/main.m "target/$target/release/libbrown_noise_core.a" -o "$part"
    strip -x "$part"
    parts+=("$part")
done
if ((${#parts[@]} == 1)); then mv -- "${parts[0]}" "$app/Contents/MacOS/Nois";
else lipo -create "${parts[@]}" -output "$app/Contents/MacOS/Nois"; fi
plutil -lint macos/Info.plist
cp macos/Info.plist "$app/Contents/Info.plist"
if [[ -n "${NOIS_SIGN_IDENTITY:-}" ]]; then
    codesign --force --sign "$NOIS_SIGN_IDENTITY" --options runtime --timestamp "$app"
else
    codesign --force --sign - --timestamp=none "$app"
fi
codesign --verify --strict --all-architectures "$app"
final="$PWD/dist/Nois.app"
if [[ -e "$final" ]]; then mv -- "$final" "$stage/previous.app"; fi
if ! mv -- "$app" "$final"; then
    if [[ -e "$stage/previous.app" ]]; then mv -- "$stage/previous.app" "$final"; fi
    exit 1
fi
printf 'Built %s (%s)\n' "$final" "$(lipo -archs "$final/Contents/MacOS/Nois")"
