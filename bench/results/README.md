# Nois 2.0.0 benchmark

Audio code measured before the Arc visual refresh; the refresh changes artwork and packaging only.

- macOS 15.3.1 · Intel Core i7-8700 · native x86_64 release build.
- Brown noise, full range, 35% volume, final output mixer muted.
- 130 process samples per configuration, including 65 playback samples.
- 20 start/stop checks in each configuration; all 40 released the audio engine.
- RAM is macOS physical footprint in MiB, not RSS.
- CPU is process CPU time over elapsed time as % of one logical core, excluding system audio-server work.
- Apple Silicon runtime was not benchmarked.

[Media keys on](intel-media-on.csv) · [Media keys off](intel-media-off.csv) · [Summary](intel-summary.txt)

## Reproduce

On a Mac with an audio output device and a logged-in desktop session:

```sh
bash build.sh --universal
bash bench/run.sh dist/usage/default
bash bench/run.sh dist/usage/media-off --no-media
python3 bench/summarize.py dist/usage/default dist/usage/media-off
```

The probe runs separately using isolated preferences and the release audio path.

Figures vary by system and device. A short run cannot rule out a long-running memory leak.
