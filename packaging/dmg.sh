#!/bin/bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
command -v create-dmg >/dev/null || { printf 'Install create-dmg first: brew install create-dmg\n' >&2; exit 1; }
app="$PWD/dist/Nois.app"
lipo "$app/Contents/MacOS/Nois" -verify_arch x86_64 arm64
codesign --verify --strict --all-architectures "$app"
work="$(mktemp -d "${TMPDIR:-/tmp}/nois-dmg.XXXXXX")"
trap 'rm -rf "$work"' EXIT
mkdir "$work/source"
ditto "$app" "$work/source/Nois.app"
python3 packaging/background.py "$work/background@2x.png"
# Finder treats matching @1x and @2x backgrounds as one image via a multi-resolution TIFF.
sips -z 420 660 "$work/background@2x.png" --out "$work/background.png" >/dev/null
tiffutil -cathidpicheck "$work/background.png" "$work/background@2x.png" -out "$work/background.tiff"
flags=()
if [[ -n "${NOIS_SIGN_IDENTITY:-}" ]]; then
    flags+=(--codesign "$NOIS_SIGN_IDENTITY")
fi
if [[ -n "${NOIS_NOTARY_PROFILE:-}" ]]; then
    [[ -n "${NOIS_SIGN_IDENTITY:-}" ]] || { printf 'Notarization requires NOIS_SIGN_IDENTITY.\n' >&2; exit 1; }
    flags+=(--notarize "$NOIS_NOTARY_PROFILE")
fi
create-dmg --volname 'Nois for Mac' --window-size 660 420 --background "$work/background.tiff" \
    --icon-size 95 --icon 'Nois.app' 174 235 --hide-extension 'Nois.app' \
    --app-drop-link 486 235 "${flags[@]+${flags[@]}}" "$work/Nois.dmg" "$work/source"
hdiutil verify "$work/Nois.dmg"
if [[ -n "${NOIS_NOTARY_PROFILE:-}" ]]; then xcrun stapler validate "$work/Nois.dmg"; fi
mv -f -- "$work/Nois.dmg" 'dist/Nois.dmg'
(cd dist && shasum -a 256 Nois.dmg > SHA256SUMS.txt)
