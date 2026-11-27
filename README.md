<p align="center"><img src="site/nois.svg" width="80" height="80" alt="Nois"></p>

<h1 align="center">Nois for Mac</h1>
<p align="center"><strong>Replace music with focus.</strong></p>
<p align="center"><a href="https://nois.sigma-inc.work/">Website</a> · <a href="https://github.com/bswiderski-code/nois/releases/download/v2.0.0-preview.1/Nois.dmg">Download for Mac</a></p>

---

You open Spotify to drown out the room.

Then you skip a song, look for a better playlist, or wait for the chorus.

Music can be a quick hit of stimulation, like scrolling or ordering fast food.

Calling it a focus playlist doesn’t make it less distracting.

If all you need is background sound, skip the streaming app.

Nois plays steady brown noise from your menu bar.

## Install

- Open `Nois.dmg` and drag Nois to Applications.
- Launch Nois and click the **N** in your menu bar.
- Choose whether to open at login. Sound always starts off.

**macOS 13+ · Apple Silicon & Intel · No Dock icon**

The current [GitHub preview](https://github.com/bswiderski-code/nois/releases/tag/v2.0.0-preview.1) is not notarized.

## Controls

| Action | Default shortcut |
|:--|:--|
| Play / stop | `⌃⌥⌘B` |
| Quieter | `⌃⌥⌘↓` |
| Louder | `⌃⌥⌘↑` |

Pick brown or white noise and a cutoff under **Sound**.

Change a key binding under **Edit Shortcuts…**.

The Mac’s ⏯ key works when Nois is the active Now Playing app.

## Benchmarks

| State | RAM | CPU |
|:--|--:|--:|
| Fresh idle | 7.90 MiB | 0.012% |
| Playing | 11.62 MiB | 0.358% |
| Stopped | 11.70 MiB | 0.015% |
| Idle after 20 start/stop cycles | 12.25 MiB | 0.018% |

Nois 2.0.0, macOS 15.3.1, Intel Core i7-8700, media keys on.

RAM is median macOS physical footprint; CPU is median % of one logical core.

The probe renders real Core Audio output with the final mixer muted.

[Raw measurements and reproduction steps](bench/results/README.md)

## Build

```sh
rustup target add x86_64-apple-darwin aarch64-apple-darwin
bash build.sh --universal
```

Nois uses Rust for audio synthesis and AppKit for its menu bar controls.

The app has no account, streaming service, or third-party runtime.
