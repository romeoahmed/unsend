# From the drawing desk to the master

[Unsent](../README.md) &ensp;·&ensp; [Targets](#choose-a-render) &ensp;·&ensp; [Inspect a shot](#check-a-shot) &ensp;·&ensp; [Timing](#one-clock) &ensp;·&ensp; [HDR](#the-hdr-master) &ensp;·&ensp; [Release checks](#what-publish-checks)

The edit has 64 shots. To change one of them, start with its entry in [Edit.swift](../src/Timeline/Edit.swift) and follow the drawing call into [Scenes](../src/Scenes). The same code can expose a single frame, a fast cut with sound or a full-resolution master.

## Toolchain

The release was built on Apple silicon with macOS 27.2, Xcode 27.2, Swift 6.4, Metal Shading Language 4.1, Meson 1.12, Ninja 1.13, Bash 5.3, Python 3.15 and FFmpeg 9.1. These are the versions used for the render. [Meson](../meson.build) checks the tools it needs at setup.

- **Drawing** · Select the full Xcode developer directory. The camera compiles the shader at launch on a Metal 4 GPU. Core Text uses Futura Condensed Extra Bold, Bodoni 72 Book Italic, DIN Alternate Bold and Menlo Bold. Enable missing faces in Font Book. [Typesetting.swift](../src/Drawing/Typesetting.swift) lists the exact PostScript names.
- **Equations** · LuaLaTeX builds [14 impressions](../assets/equations.tex) as tightly cropped vector pages with `standalone`, `amsmath`, `unicode-math` and New Computer Modern Book. The font files are `NewCM10-Book.otf` and `NewCMMath-Book.otf`. [MacTeX without the GUI](https://formulae.brew.sh/cask/mactex-no-gui) includes the TeX Live distribution.
- **Media** · The viewing copies use libx264 and AAC. Both colour paths use zscale. The master adds FFV1 and SVT-AV1. Meson looks for FFmpeg on `PATH`, with a fallback to [Homebrew’s ffmpeg-full](https://formulae.brew.sh/formula/ffmpeg-full) when FFmpeg or the required zscale filter is missing. If an installed build has zscale but lacks an encoder, put the full build first before setup.

```sh
brew install bash meson ninja python@3.15 ffmpeg-full
# Skip the cask if the TeX packages and fonts are already available.
brew install --cask mactex-no-gui
export PATH="$(brew --prefix ffmpeg-full)/bin:$(brew --prefix)/bin:/Library/TeX/texbin:$PATH"
```

From the repository root, choose one setup for a new `build/` directory.

```sh
# Stills, tests and individual shots
meson setup build
```

```sh
# All of the above plus movies
song="/absolute/path/to/Sleepwalker.m4a"
meson setup build -Dmusic="$song"
```

To add or change the recording later, use `meson configure build -Dmusic="$song"`. The next compile regenerates the build graph. Use the original 24-bit stereo ALAC file with 10,176,000 samples per channel at 48 kHz. Meson reports the selected FFmpeg, whether music is configured and whether AV1 HDR10 is available.

## Choose a render

Run `meson compile -C build TARGET`. The first two targets work without the song. Paths in this table are relative to `build/`.

| Target     | Product                           | Purpose                                                                                   |
| ---------- | --------------------------------- | ----------------------------------------------------------------------------------------- |
| `study`    | `white-dragon.png`                | 3840 × 2160 character turnaround                                                          |
| `cover`    | `cover.png`                       | 3840 × 2160 still from frame 326, distinct from the illustrated repository cover          |
| `review`   | `review.mp4`                      | 960 × 540 with sound and chapters, one time sample per frame                              |
| `motion`   | `white-dragon-motion.mp4`         | 1080p gesture rehearsal, 693 frames from 20.000 to 31.550 s, with trimmed and faded sound |
| `preview`  | `unsent-sdr.mp4`                  | Full 1080p viewing copy with the final shutter                                            |
| `negative` | `negative.nut` and `negative.csv` | 2160p FFV1 image sequence in NUT and a reading for every frame                            |
| `master`   | `unsent-hdr.mp4`                  | AV1 HDR10 master with the original audio packets                                          |

Use `publish-sdr` or `publish-hdr` to build, check and replace just that movie in `film/`. The combined `publish` target also copies the rehearsal, still and turnaround. All three operate locally. The [build graph](../meson.build) uses [custom targets](https://mesonbuild.com/Reference-manual_functions_custom_target.html) for reusable outputs and [run targets](https://mesonbuild.com/Reference-manual_functions_run_target.html) for the requested release checks.

Six workers draw concurrently by default. Set `meson configure build -Dworkers=4` to use less memory. At 4K, each worker holds about 237 MiB for three half-float RGBA images and one 16-bit planar RGB output, before caches and encoder memory. Increasing this setting changes the drawing concurrency. SVT-AV1 schedules its own work.

## Check a shot

The moth reaches the hand at about **03:14.10**. Frame 11,655 is a little later, during the hand’s response. This example runs from the repository root after either setup.

```sh
meson compile -C build unsent equations
set -o pipefail
build/unsent render sdr \
  --model assets/decoder.json --equations build/equations.pdf \
  --shader src/Camera/Grade.metal --width 1920 --first 11655 --count 1 |
  ffmpeg -v error -f rawvideo -pixel_format gbrp16le \
    -video_size 1920x1080 -framerate 60 -i - \
    -frames:v 1 -pix_fmt rgb24 -update 1 -y build/arrival.png
```

For the contact itself, compare twelve successive frames, left to right, starting at 03:14.00. Drawing at 1080p keeps the three-sample shutter. The crop isolates the moth and the hand at the original pixel scale.

```sh
build/unsent render sdr \
  --model assets/decoder.json --equations build/equations.pdf \
  --shader src/Camera/Grade.metal --width 1920 --first 11640 --count 12 --workers 4 |
  ffmpeg -v error -f rawvideo -pixel_format gbrp16le \
    -video_size 1920x1080 -framerate 60 -i - \
    -vf 'crop=480:384:340:336,tile=4x3' -frames:v 1 -pix_fmt rgb24 -update 1 -y build/contact.png
```

`--first` is a zero-based frame index on the full timeline. `--width` takes multiples of 16 from 160 through 3840. The aspect ratio stays 16:9. Direct calls that overlap frames 9,485 through 11,099 also need `--music "$song"`. The standalone camera receives its arguments directly, without reading the Meson configuration. Use a fresh path for `--meter` if you want the raw light readings.

In the second row of `build/contact.png`, look for the gap closing between the feet and the finger. Watch the [index finger](../src/WhiteDragon/Hands/Finger.swift) and the [palm](../src/WhiteDragon/Hands/Palm.swift) relative to the prop. In [Trace](../src/Scenes/Echo/Trace.swift) the fingertip hovers. In [Arrival](../src/Scenes/Coda/Arrival.swift) the pad yields, the wrist follows and the other fingers curl. The moth’s feet and the hand share the same joint transforms. A second animation curve for the landing point would let the moth slide when the torso leans.

## One clock

[Score.swift](../src/Timeline/Score.swift) places vocal attacks and musical events in seconds. [Edit.swift](../src/Timeline/Edit.swift) maps a cue at time $t$ to the first frame at or after it, $\lceil 60t\rceil$. The first “losing” starts at 40.035 s. Its chapter opens at frame 2,403, or 40.050 s. At 48 kHz each video frame covers exactly 800 stereo sample frames.

Run `build/unsent timing` for one tab-separated row containing frame rate, frame count, cover index, rehearsal start, rehearsal length and sample rate. Run `build/unsent chapters` for FFmetadata on a 1/60 time base. The shell scripts and the release inspector use these same values.

At 1920 pixels wide and above, a shot normally draws at its centre time and at two nearby times. [The shader](../src/Camera/Grade.metal) combines each display-referred channel with a weighted root mean square.

$$
C = \sqrt{0.60 C_0^2 + 0.20 C_{-}^2 + 0.20 C_{+}^2}
$$

A hard cut drops the outer samples if they would include another shot. During the 15 moving-post wipes, both scenes continue behind the post. Their shutter widths blend as the post passes. A shot can therefore be asked to draw slightly before its nominal start.

[Pose](../src/WhiteDragon/Pose.swift) evaluates the same reach cue at delays of 78, 141 and 244 ms for elbow, wrist and cloth. During [flight](../src/WhiteDragon/Flight/WingBeat.swift), the wing wrist trails the shoulder by 68 ms and the tip by a further 82 ms. Sampling a function of time keeps these offsets intact when workers finish in a different order.

For the tunnel, [AudioAnalysis](../src/Timeline/AudioAnalysis.swift) mixes the source channels equally and centres a 4,096-sample Hann window every 400 samples. The 120 spectra per second cover 156 ≤ t < 185 s, including a lead-in for the trailing shapes. Each of 64 logarithmic bands from 35 Hz to 16 kHz takes the strongest bin in its range. The animation maps the interval from −65 to −4 dB onto zero to one and interpolates between windows. The waveform uses the same mono excerpt.

## How a frame travels

1. [Artwork](../src/Artwork.swift) shares the recorded decoder values and sound analysis. Each worker has its own PDF reader and Core Text cache. Core Graphics draws premultiplied half-float RGBA in sRGB, using a 1920 × 1080 coordinate system with the origin at the upper left.
2. [Renderer](../src/Camera/Renderer.swift) points each drawing surface directly into a Metal buffer. [ColorGrader](../src/Camera/ColorGrader.swift) shares the compiled pipeline and [Metal 4 command queue](https://developer.apple.com/documentation/metal/mtl4commandqueue). Each worker owns its allocator, command buffer, argument table and writable memory.
3. [Grade.metal](../src/Camera/Grade.metal) samples all colour channels at the same position to keep fine facial outlines clean. It adds paper texture and a halftone screen, then writes full-range 16-bit G, B and R planes. Workers take turns writing completed frames to the pipe in timeline order. A slow encoder naturally limits the number of frames in flight.
4. [render.sh](../tools/render.sh) uses [FFmpeg’s zscale filter](https://ffmpeg.org/ffmpeg-filters.html#zscale) for the matrix, limited range and 4:2:0 conversion, with left chroma siting, spline36 filtering and ordered dithering. Transfer and primaries stay fixed across the filter. The SDR movie uses H.264 High, level 4.2, CRF 14.5 with the animation tune. The viewing copy attenuates the soundtrack by 3 dB before encoding AAC-LC at a target of 320 kbit/s.

## The HDR master

Once the viewing copy looks right, run the independent HDR target.

```sh
meson compile -C build publish-hdr
```

Allow space for the intermediate and destination files. On the release machine (Apple M5, 24 GB), the negative occupied about **67 GiB**. Rendering it took about 24 minutes. Encoding took another 65 minutes with SVT-AV1 4.3. For comparison, the full SDR render took about 5½ minutes. These times exclude playback checks and vary with hardware and load.

### From ink to light

The grade raises the ink channels to 2.37 and converts to BT.2020 using a blend of the BT.709 and P3-D65 conversion matrices, weighted 0.29 and 0.71. The base scale is 181 cd/m². Two smooth masks reserve extra light for vermilion and near-neutral silver highlights. The shader then applies the inverse ST 2084 electro-optical transfer function to encode PQ.

The meter works on linear light before PQ. For each pixel it takes the largest of R, G and B. Each 16 × 16 threadgroup reduces these values to a peak and a sum. [Metal’s grid sizing](https://developer.apple.com/documentation/metal/calculating-threadgroup-and-grid-sizes) allows a shorter final row of groups. The shader uses the actual SIMD group count and a threadgroup barrier before the first group reads the partials. At a height of 180, for example, the last group is only four rows tall. See the [Metal Shading Language Specification](https://developer.apple.com/metal/resources/) under grid attributes, SIMD-group functions and memory ordering.

[The meter reader](../tools/meter.py) rounds up the highest pixel peak for MaxCLL and the highest frame mean for MaxFALL. The release measured **536 and 137 cd/m²** respectively. The P3-D65 mastering display metadata describes a separate reference range of 0.0001 to 1,000 cd/m².

### From the negative to AV1

FFV1 losslessly preserves the 10-bit Y′CbCr samples after chroma conversion. The negative uses intra frames, 16 slices and slice checksums. The render writes its CSV in a temporary directory and validates it before replacing either output. It installs the new CSV last. If the pair is interrupted between renames, a missing CSV tells Ninja to rebuild the pair.

[master.sh](../tools/master.sh) restores the colour description that the NUT demuxer leaves unspecified. It uses `setparams` and disables automatic format conversion, keeping those 10-bit samples in BT.2020 non-constant luminance throughout the handoff. [libsvtav1](https://ffmpeg.org/ffmpeg-codecs.html#libsvtav1) encodes Main profile, level 5.2, High tier at preset 2 and CRF 10. The MP4 carries a copy of the original ALAC track. Keeping the negative allows another encode after an encoder-only change.

## What publish checks

[The release inspector](../tools/publish.py) checks every requested edition before copying any of them. It [stages each file](https://docs.python.org/3.15/library/pathlib.html#pathlib.Path.copy_into) on the destination volume and installs it in one rename.

- **Clock and playback** · FFprobe checks packet timing, duration, chapter boundaries and keyframes. [AVFoundation](../tools/Playback.swift) seeks to each of the 21 chapter starts and the last frame, checks colour attachments and samples the closing black hold. FFmpeg decodes both tracks in full.
- **HDR** · The inspector compares the MP4 display and content-light metadata with the AV1 frame metadata using each format’s units. See the [AV1 ISO media binding](https://aomediacodec.github.io/av1-isobmff/). It also compares mean Y′, Cb and Cr codes against the negative at five points. A change greater than two 10-bit steps flags a possible second conversion. This test catches broad colour shifts. Fine linework and motion still need a visual pass.
- **Sound** · The master’s 2,485 ALAC packets matched the recording in presentation time, duration, size and SHA-256 digest. The SDR mix is encoded separately.

After delivery, `meson compile -C build --clean` removes generated targets while keeping the build configuration. Removing the disposable `build/` directory also clears its TeX and Swift caches. The copies under `film/` are independent.

## Editing the source

The [Studio file list](../src/meson.build) groups drawing, models, scenery, character views and the edit into one Swift library shared by the camera and the verification executable. Give new files distinct basenames within a target. For changes across the project, the formatter and lint commands are below. For a small patch, supply just the affected files.

```sh
xcrun swift-format format -i -r src tests tools
xcrun swift-format lint -r -s src tests tools
xcrun clang-format -i src/Camera/Grade.metal
meson format -i -r meson.build
meson format -i meson.options
ruff format tests tools
ruff check tests tools
shellcheck tools/*.sh
```

Ruff and ShellCheck are optional development tools. Run `meson test -C build --print-errorlogs` for the two [test suites](../tests/meson.build). The first covers timing, mathematics, sound and assets. The second draws a short excerpt on the GPU with one and four workers and compares the pixels and readings, then checks paper white and the fade. With a recording configured it also exercises the measured audio passage.
