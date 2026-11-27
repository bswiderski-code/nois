# Nois release checklist

## Published releases

- Repository: `bswiderski-code/nois`.
- Current: `v2.1.0`, published as a regular release. The installer is not notarized.
- Previous: `v2.0.0-preview.1`.
- Assets: `Nois.dmg` and `SHA256SUMS.txt`.
- Raw Intel benchmarks and reproduction steps are in `bench/results/`.
- Publishing the source does not grant an open-source license.

## Before shipping a notarized release

1. Decide what license to grant for the source, if any.
2. Test the installed app on Intel and Apple Silicon hardware.
3. Test both answers to Open at Login on a fresh macOS user.
4. Verify Nois opens stopped after signing out and back in.
5. Sign and notarize the app and DMG for ordinary Gatekeeper installs.
6. Verify the downloaded DMG, signature, and checksum before publishing.
7. Point the website and README to the stable GitHub release asset.

```sh
export NOIS_SIGN_IDENTITY='Developer ID Application: …'
export NOIS_NOTARY_PROFILE='nois-release'
bash build.sh --universal
bash packaging/dmg.sh
(cd dist && shasum -a 256 -c SHA256SUMS.txt)
xcrun stapler validate dist/Nois.dmg
```

`packaging/dmg.sh` also needs `create-dmg` and Pillow.

## Website

`site/` is static HTML, CSS, and SVG. Downloads are served by GitHub Releases.

Deploy the static-assets-only Cloudflare Worker with:

```sh
npx wrangler@4.169.0 deploy
```

Its custom domain is `nois.sigma-inc.work`.

The Pages project `nois` (`nois-99v.pages.dev`) can serve as a backup.

The site uses the measured colors and typography roles from [Arc DesignMD](https://designmd.me/discover/arc/raw).
