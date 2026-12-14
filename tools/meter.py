"""The edit's frame clock and one reading per exposed HDR frame."""

import csv
import math
import sys
from collections.abc import Iterator
from pathlib import Path
from typing import NamedTuple, Self


class Timing(NamedTuple):
    fps: int
    frames: int
    cover: int
    motion_start: int
    motion_frames: int
    sample_rate: int

    @classmethod
    def read(cls, path: Path) -> Self:
        return cls(*map(int, path.read_text().split()))


def readings(path: Path, first: int = 0) -> Iterator[tuple[float, float]]:
    """Read consecutive per-frame MaxRGB peaks and means, in cd/m²."""
    with path.open(newline="") as stream:
        rows = csv.reader(stream)
        if next(rows, None) != ["frame", "peak", "average"]:
            raise ValueError("Invalid light meter header")
        for frame, (index, high, mean) in enumerate(rows, first):
            frame_peak, frame_mean = float(high), float(mean)
            if index != str(frame) or not (
                0 <= frame_peak <= 1000 and 0 <= frame_mean <= frame_peak + 0.001
            ):
                raise ValueError(f"Invalid exposure at frame {frame}")
            yield frame_peak, frame_mean


def levels(path: Path, frames: int) -> tuple[int, int]:
    """Return MaxCLL and MaxFALL rounded up in cd/m²."""
    peak = average = 0.0
    count = 0
    for count, (high, mean) in enumerate(readings(path), 1):
        peak, average = max(peak, high), max(average, mean)
    if count != frames or peak < 100 or average <= 0:
        raise ValueError(
            f"Incomplete exposure ({count}/{frames} frames, peak {peak}, average {average})"
        )
    return math.ceil(peak), math.ceil(average)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("Usage: meter.py EXPOSURE.csv TIMING.tsv")
    try:
        print(
            *levels(Path(sys.argv[1]), Timing.read(Path(sys.argv[2])).frames), sep=","
        )
    except (ValueError, OSError) as error:
        sys.exit(f"Light meter failed: {error}")
