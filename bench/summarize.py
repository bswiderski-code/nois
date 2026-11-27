#!/usr/bin/env python3
"""Validate and summarize the raw usage probe CSV files (standard library only)."""
import csv
import statistics
import sys
from pathlib import Path

MIB = 1024**2
EXPECTED = {"cold_idle": 15, "playing": 65, "stopped": 15, "cycle_stopped": 20, "post_cycles": 15}


def summarize(directory: Path) -> None:
    with (directory / "usage.csv").open(newline="") as stream:
        rows = list(csv.DictReader(stream))
    log = (directory / "run.log").read_text()
    if "BENCH PASS: all samples matched engine state, 20 start/stop cycles verified" not in log:
        raise ValueError(f"Probe did not complete successfully: {directory}")
    assert len(rows) == sum(EXPECTED.values())
    assert all(float(a["wall_s"]) < float(b["wall_s"]) for a, b in zip(rows, rows[1:]))
    print(f"\n{directory.name}: {len(rows)} samples, {float(rows[-1]['wall_s']):.1f}s elapsed")
    print("phase          N   footprint MiB median [min, max]  RSS MiB median    CPU% median / avg / max")
    groups = {}
    cursor = 0
    for phase, count in EXPECTED.items():
        data = rows[cursor:cursor + count]
        cursor += count
        assert all(row["phase"] == phase and int(row["phase_sample"]) == i for i, row in enumerate(data, 1))
        assert all(int(row["engine_running"]) == (phase == "playing") for row in data)
        assert all((int(row["frames"]) > 0) == (phase == "playing") for row in data)
        footprints = [int(row["footprint_bytes"]) / MIB for row in data]
        rss = [int(row["rss_bytes"]) / MIB for row in data]
        cpu = [float(row["cpu_percent"]) for row in data if row["cpu_percent"]]
        groups[phase] = footprints
        cpu_text = f"{statistics.median(cpu):.3f} / {statistics.mean(cpu):.3f} / {max(cpu):.3f}" if cpu else "—"
        print(f"{phase:<14} {count:>2}   {statistics.median(footprints):>6.2f} [{min(footprints):.2f}, {max(footprints):.2f}]"
              f"{statistics.median(rss):>14.2f}    {cpu_text}")
        if phase == "playing":
            assert all(int(a["frames"]) < int(b["frames"]) for a, b in zip(data, data[1:]))
            frames = int(data[-1]["frames"]) - int(data[0]["frames"])
            duration = float(data[-1]["wall_s"]) - float(data[0]["wall_s"])
            print(f"  {frames:,} render frames over {duration:.1f}s, {frames/duration:,.0f} frames/s")
    cycling = groups["cycle_stopped"]
    print(f"  cycle 1 → 20 footprint: {cycling[0]:.2f} → {cycling[-1]:.2f} MiB; "
          f"first 5 → last 5 median: {statistics.median(cycling[:5]):.2f} → {statistics.median(cycling[-5:]):.2f} MiB")
    avg = {phase: statistics.median(values) for phase, values in groups.items()}
    print(f"  stopped − cold: {avg['stopped'] - avg['cold_idle']:+.2f} MiB; "
          f"post-cycles − stopped: {avg['post_cycles'] - avg['stopped']:+.2f} MiB; "
          f"playing − stopped: {avg['playing'] - avg['stopped']:+.2f} MiB")


if __name__ == "__main__":
    for arg in sys.argv[1:]:
        summarize(Path(arg))
