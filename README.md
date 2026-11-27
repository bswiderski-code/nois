<p align="center"><img src="site/nois.svg" width="80" height="80" alt="Nois"></p>

<h1 align="center">Nois for Mac</h1>
<p align="center"><strong>Replace music with focus.</strong></p>
<p align="center"><a href="https://nois.sigma-inc.work/">Website</a> · <a href="https://github.com/bswiderski-code/nois/releases/download/v2.1.0-rc.1/Nois.dmg">Download for Mac</a></p>

---

If you put music on to drown out the room, you might only need background sound.

Lyrics can compete with what you’re reading or writing.

Tracks and playlists give you something else to manage.

Nois plays steady brown or white noise from your Mac’s menu bar.

## Install

- Open `Nois.dmg` and drag Nois to Applications.
- Launch Nois and click the **N** in your menu bar.
- Choose whether to open at login. Sound always starts off.

**macOS 13+ · Apple Silicon & Intel · No Dock icon**

The [2.1 release candidate](https://github.com/bswiderski-code/nois/releases/tag/v2.1.0-rc.1) is not notarized. macOS may block the first launch.

## Controls

| Action | Default shortcut |
|:--|:--|
| Play / stop | `⌃⌥⌘B` |
| Quieter | `⌃⌥⌘↓` |
| Louder | `⌃⌥⌘↑` |

Pick brown or white noise and a cutoff under **Sound**.

Change shortcuts, media keys, or **Open at Login** under **Settings…**.

The Mac’s ⏯ key works when Nois is the active Now Playing app.

## Benchmarks

| State | RAM | CPU |
|:--|--:|--:|
| Fresh idle | 7.92 MiB | 0.012% |
| Playing | 11.24 MiB | 0.350% |
| Stopped | 11.21 MiB | 0.011% |
| Idle after 20 start/stop cycles | 11.62 MiB | 0.017% |

Optimized 2.1 audio engine on macOS 15.3.1, Intel Core i7-8700, media keys on.

RAM is median macOS physical footprint; CPU is median % of one logical core.

The probe renders real Core Audio output with the final mixer muted.

[Before/after results and raw measurements](bench/results/OPTIMIZATION.md)

## Build

```sh
rustup target add x86_64-apple-darwin aarch64-apple-darwin
bash build.sh --universal
```

Nois uses Rust for audio synthesis and AppKit for its menu bar controls.

The app has no account, streaming service, or third-party runtime.
