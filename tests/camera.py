"""Compare serial and parallel exposures across a cut, then check paper and black."""

import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

from meter import Timing, readings


def check(directory: Path) -> None:
    timing, camera, model, equations, shader, *music = sys.argv[1:]
    edit = Timing.read(Path(timing))
    assets = [
        "--model",
        model,
        "--equations",
        equations,
        "--shader",
        shader,
    ]
    if music:
        assets.extend(["--music", *music])

    def render(mode: str, width: int, first: int, count: int, workers: int):
        log = directory / f"{first}-{workers}.csv"
        options = [
            "--width",
            width,
            "--first",
            first,
            "--count",
            count,
            "--workers",
            workers,
            "--meter",
            log,
        ]
        result = subprocess.run(
            [camera, "render", mode, *assets, *map(str, options)],
            check=True,
            stdout=subprocess.PIPE,
        )
        levels = list(readings(log, first))
        if (
            len(result.stdout) != width * (width * 9 // 16) * 6 * count
            or len(levels) != count
        ):
            raise ValueError(f"Incomplete camera output at frame {first}")
        return result.stdout, levels

    # Both cuts leave a partial worker round and partial GPU threadgroups.
    # With a recording, the tunnel and the roof also use the measured spectrum.
    first = (162 if music else 108) * edit.fps
    if render("hdr", 320, first, 13, 1) != render("hdr", 320, first, 13, 4):
        raise ValueError("Pixels or meter readings depend on worker count")

    # The ticket contains a PDF impression and uses three temporal samples.
    _, daylight = render("sdr", 1920, 13 * edit.fps + edit.fps // 2, 2, 1)
    if not all(50 < peak <= 100.001 and mean > 0 for peak, mean in daylight):
        raise ValueError("Unexpected ticket exposure")

    _, night = render("hdr", 320, edit.frames - 2, 2, 2)
    if any(peak or mean for peak, mean in night):
        raise ValueError("The film did not fade to black")


if __name__ == "__main__":
    with TemporaryDirectory() as temp:
        check(Path(temp))
