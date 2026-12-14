#!/usr/bin/env python3
"""Check the requested editions before replacing local copies in film/."""

import argparse
import json
import subprocess
import sys
from fractions import Fraction
from itertools import pairwise
from pathlib import Path
from tempfile import TemporaryDirectory

from meter import Timing, levels


def require(condition: bool, detail: str) -> None:
    if not condition:
        raise ValueError(detail)


def match(label: str, values: dict, **expected) -> None:
    for key, reference in expected.items():
        actual = values.get(key)
        require(
            actual == reference, f"{label} {key} was {actual!r}, expected {reference!r}"
        )


class Inspector:
    def __init__(self, ffmpeg: Path, ffprobe: Path, playback: Path, timing: Timing):
        self.ffmpeg = ffmpeg
        self.ffprobe = ffprobe
        self.playback = playback
        self.timing = timing

    def probe(self, path: Path, *options: str) -> dict:
        result = subprocess.check_output(
            [self.ffprobe, "-v", "error", "-of", "json", *options, path]
        )
        return json.loads(result)

    def chapters(self, path: Path) -> list[dict]:
        # FFprobe handles escaped text and the chapter time base.
        cuts = self.probe(path, "-f", "ffmetadata", "-show_chapters")["chapters"]
        for cut in cuts:
            match("Chapter", cut, time_base=f"1/{self.timing.fps}")
        return cuts

    def audio_packets(self, path: Path) -> list[dict]:
        info = self.probe(
            path,
            "-select_streams",
            "a:0",
            "-show_packets",
            "-show_data_hash",
            "sha256",
            "-show_entries",
            "stream=time_base:packet=pts,duration,size,data_hash",
        )
        match(
            "Audio clock", info["streams"][0], time_base=f"1/{self.timing.sample_rate}"
        )
        packets = info["packets"]
        require(
            bool(packets) and all(p.get("data_hash") for p in packets),
            f"Missing audio hashes for {path}",
        )
        return packets

    def picture(self, path: Path) -> None:
        streams = self.probe(path, "-show_streams")["streams"]
        require(len(streams) == 1, f"Extra streams in {path}")
        match(
            path.name,
            streams[0],
            codec_name="png",
            width=3840,
            height=2160,
            pix_fmt="rgb24",
        )

    def hdr(self, path: Path, meter: Path, video: dict) -> None:
        frames = self.probe(
            path, "-read_intervals", "%+#9", "-select_streams", "v:0", "-show_frames"
        )["frames"]
        maxima = levels(meter, self.timing.frames)
        primaries = {
            "red_x": 0.680,
            "red_y": 0.320,
            "green_x": 0.265,
            "green_y": 0.690,
            "blue_x": 0.150,
            "blue_y": 0.060,
            "white_point_x": 0.3127,
            "white_point_y": 0.3290,
        }
        # MP4 mdcv and AV1 HDR_MDCV encode the same display in different units.
        for name, scope, xy, low in (
            ("MP4", video, 50000, 10000),
            ("AV1", frames[0], 65536, 16384),
        ):
            metadata = {
                item["side_data_type"]: item for item in scope["side_data_list"]
            }
            display = metadata["Mastering display metadata"]
            expected = {
                key: Fraction(round(x * xy), xy) for key, x in primaries.items()
            }
            expected["min_luminance"] = Fraction(round(0.0001 * low), low)
            expected["max_luminance"] = Fraction(1000)
            match(name, {key: Fraction(display[key]) for key in expected}, **expected)
            match(
                name,
                metadata["Content light level metadata"],
                max_content=maxima[0],
                max_average=maxima[1],
            )
        print(f"Measured MaxCLL {maxima[0]} and MaxFALL {maxima[1]} cd/m²", flush=True)

    def read_frames(self, *args: str | Path) -> str:
        return subprocess.check_output(
            [
                self.ffmpeg,
                "-nostdin",
                "-v",
                "error",
                "-xerror",
                *args,
                "-f",
                "null",
                "-",
            ],
            text=True,
        )

    def plane_means(self, path: Path, time: str) -> list[float]:
        # Restrict the filter graph itself to one frame so any lookahead from
        # the decoder cannot add a second set of readings to stdout.
        stats = self.read_frames(
            "-noauto_conversion_filters",
            "-ss",
            time,
            "-threads",
            "4",
            "-i",
            path,
            "-map",
            "0:v:0",
            "-vf",
            "trim=end_frame=1,signalstats,metadata=mode=print:file=-",
        )
        fields = dict(
            line.split("=", 1)
            for line in stats.splitlines()
            if line.startswith("lavfi.")
        )
        return [float(fields[f"lavfi.signalstats.{channel}AVG"]) for channel in "YUV"]

    def colour(self, negative: Path, hdr: Path) -> None:
        # These frames contain broad fields of blue, paper, vermilion and night
        # sky. A second matrix conversion shifts their mean codes even when the
        # output has correct HDR metadata. Allow two 10-bit steps for compression.
        for time in ("33.700", "87.750", "157.300", "168.250", "194.900"):
            source = self.plane_means(negative, time)
            decoded = self.plane_means(hdr, time)
            shift = [round(b - a, 3) for a, b in zip(source, decoded, strict=True)]
            require(
                all(abs(value) <= 2 for value in shift),
                f"YUV drift at {time} s {shift}",
            )
            print(f"YUV mean differences at {time} s {shift}", flush=True)

    def timeline(self, path: Path, timescale: str, chapters: list, cuts: list) -> None:
        packets = self.probe(
            path,
            "-select_streams",
            "v:0",
            "-show_packets",
            "-show_entries",
            "packet=pts,dts,duration,flags",
        )["packets"]
        unit = Fraction(timescale) * self.timing.fps
        frames = sorted(row["pts"] for row in packets)
        require(
            len(frames) == self.timing.frames
            and all(pts * unit == i for i, pts in enumerate(frames)),
            f"Missing or duplicate frame in {path}",
        )
        require(
            all(row["duration"] * unit == 1 for row in packets),
            "Variable frame duration",
        )
        require(all(a["dts"] < b["dts"] for a, b in pairwise(packets)), "Decode order")
        keys = {row["pts"] * unit for row in packets if "K" in row["flags"]}

        for actual, cut in zip(chapters, cuts, strict=True):
            factor = Fraction(actual["time_base"]) * self.timing.fps
            title = cut["tags"]["title"]
            match("Chapter", actual["tags"], title=title)
            require(
                actual["start"] * factor == cut["start"]
                and actual["end"] * factor == cut["end"],
                f"Chapter duration for {title}",
            )
            require(cut["start"] in keys, f"No keyframe at {title}")

    def movie(
        self, path: Path, cuts: list[dict] | None = None, meter: Path | None = None
    ) -> None:
        """Check the common tracks first. Only the full film has chapters."""
        info = self.probe(path, "-show_streams", "-show_chapters", "-show_format")
        video, audio, *other = info["streams"]
        full = cuts is not None
        frames = self.timing.frames if full else self.timing.motion_frames
        duration = Fraction(frames, self.timing.fps)
        match(
            path.name,
            video,
            nb_frames=str(frames),
            avg_frame_rate=f"{self.timing.fps}/1",
            color_range="tv",
            chroma_location="left",
        )
        match("Sound", audio, sample_rate=str(self.timing.sample_rate), channels=2)
        for track in (video, audio):
            require(
                track["duration_ts"] * Fraction(track["time_base"]) == duration,
                f"Incorrect {track['codec_type']} duration in {path.name}",
            )

        if meter is None:
            match(
                path.name,
                video,
                codec_name="h264",
                codec_tag_string="avc1",
                level=42,
                profile="High",
                pix_fmt="yuv420p",
                width=1920,
                height=1080,
                color_primaries="bt709",
                color_transfer="bt709",
                color_space="bt709",
            )
            match("Sound", audio, codec_name="aac", profile="LC")
        else:
            # The AV1 sequence header uses index 14 for level 5.2.
            match(
                path.name,
                video,
                codec_name="av1",
                codec_tag_string="av01",
                level=14,
                profile="Main",
                pix_fmt="yuv420p10le",
                width=3840,
                height=2160,
                color_primaries="bt2020",
                color_transfer="smpte2084",
                color_space="bt2020nc",
            )
            match("Sound", audio, codec_name="alac", bits_per_raw_sample="24")
            self.hdr(path, meter, video)

        if cuts is not None:
            (titles,) = other
            match(
                "Chapters",
                titles,
                codec_type="data",
                codec_tag_string="text",
                nb_frames=str(len(cuts)),
            )
            match("Movie", info["format"]["tags"], title="Unsent")
            self.timeline(path, video["time_base"], info["chapters"], cuts)
            subprocess.run(
                [
                    self.playback,
                    "hdr" if meter else "sdr",
                    path,
                    str(self.timing.fps),
                    str(frames),
                    str(len(cuts)),
                ],
                check=True,
            )
        else:
            require(not other, "Unexpected tracks in the motion study")

        print(f"Decoding every frame and both channels of {path.name}", flush=True)
        self.read_frames("-i", path, "-map", "0:v:0", "-map", "0:a:0")


def publish() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument(
        "--tools",
        type=Path,
        required=True,
        nargs=3,
        metavar=("FFMPEG", "FFPROBE", "PLAYBACK"),
    )
    parser.add_argument(
        "--edit", type=Path, required=True, nargs=2, metavar=("TIMING", "CHAPTERS")
    )
    parser.add_argument("--sdr", type=Path)
    parser.add_argument(
        "--hdr", type=Path, nargs=4, metavar=("ALAC", "NUT", "CSV", "HDR")
    )
    parser.add_argument(
        "--extras", type=Path, nargs=3, metavar=("MOTION", "COVER", "STUDY")
    )
    args = parser.parse_args()
    if not (args.sdr or args.hdr or args.extras):
        parser.error("Select at least one edition to publish")

    clock, chapters = args.edit
    inspect = Inspector(*args.tools, Timing.read(clock))
    cuts = inspect.chapters(chapters)
    files = []
    if args.sdr:
        inspect.movie(args.sdr, cuts)
        files.append(args.sdr)
    if args.hdr:
        source, negative, meter, hdr = args.hdr
        packets = inspect.audio_packets(source)
        require(
            packets == inspect.audio_packets(hdr),
            "ALAC payloads or timestamps differ from the recording",
        )
        print(
            f"Verified {len(packets)} original ALAC packets and timestamps", flush=True
        )
        inspect.colour(negative, hdr)
        inspect.movie(hdr, cuts, meter)
        files.append(hdr)
    if args.extras:
        motion, cover, study = args.extras
        inspect.movie(motion)
        inspect.picture(cover)
        inspect.picture(study)
        files.extend(args.extras)

    # Stage on the destination volume. Each finished file replaces its predecessor in one rename.
    output = args.output
    with TemporaryDirectory(dir=output, prefix=".publish-") as temporary:
        staged = [item.copy_into(temporary) for item in files]
        for item in staged:
            item.replace(output / item.name)
    print(f"Published {', '.join(item.name for item in files)} in {output.resolve()}")


if __name__ == "__main__":
    try:
        publish()
    except (
        OSError,
        ValueError,
        subprocess.CalledProcessError,
        KeyError,
        IndexError,
    ) as problem:
        sys.exit(f"Release check failed: {problem}")
