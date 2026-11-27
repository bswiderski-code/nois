# Nois performance comparison

Measured on Intel Core i7-8700, macOS 15.3.1, using the same soundcore Q30 output. Baseline: Git commit `7575dd7`. The optimized universal build contains both x86_64 and arm64; runtime benchmarks were Intel-only.

## Package size

The package-size comparison below was captured on the optimized build before the Settings panel was added. The 2.1 release candidate ships the same audio engine.

| Artifact | Baseline | Optimized |
|:--|--:|--:|
| Universal executable | 755,040 B | 257,200 B |
| Universal DMG | 410,629 B | 137,795 B |

## Rust render loop

Median nanoseconds per sample at 48 kHz, by color and cutoff. Ten intervals per build and mode; 102.4 million samples per interval. This isolates the generator from Core Audio and the UI.

| Mode | Baseline | Optimized | Reduction |
|:--|--:|--:|--:|
| Brown, full range | 4.729 | 3.386 | 28.4% |
| Brown, 1,000 Hz | 4.697 | 3.236 | 31.1% |
| White, full range | 4.720 | 1.729 | 63.4% |
| White, 1,000 Hz | 4.751 | 3.022 | 36.4% |

## App process, real Core Audio rendering

Brown noise, full range, 35% volume, media keys enabled. The output mixer was muted for testing. Each run used 130 samples, including 65 playback samples and 20 verified start/stop cycles.

| State | RAM before → after | Median CPU before → after |
|:--|--:|--:|
| Fresh idle | 7.84 → 7.92 MiB | 0.018% → 0.012% |
| Playing | 11.46 → 11.24 MiB | 0.382% → 0.350% |
| Stopped | 11.57 → 11.21 MiB | 0.012% → 0.011% |
| After 20 cycles | 11.91 → 11.62 MiB | 0.017% → 0.017% |

RAM is median process physical footprint. CPU is a share of one logical core and excludes the system audio server. Mean playback CPU was 0.379% → 0.370%; one-second maxima were 0.449% → 1.285%. The whole-process improvement was modest in this one paired run. The optimized pipeline emitted roughly 44,099 frames/s on the 44.1 kHz route instead of 48,059 frames/s and unnecessary sample-rate conversion.

[Raw process samples: before](optimization/process-before.csv) · [optimized](optimization/process-optimized.csv)

[Raw render samples: before](optimization/render-before.csv) · [optimized](optimization/render-optimized.csv)

## Reproduce

```sh
bash build.sh --universal
bash bench/render.sh dist/render.csv
bash bench/run.sh dist/usage/current
python3 bench/summarize.py dist/usage/current
```

Six Rust tests passed. The native bundle self-test passed live noise/cutoff changes, settings, global shortcut handling, MediaPlayer callbacks and idle audio-engine teardown. The mounted DMG and both code signatures were verified. The measured build was ad hoc signed. Apple Silicon runtime was not benchmarked.
