# Unsent

![A silver-haired dragon watches a red envelope drift above the night train.](film/cover-16x9.png)

<p align="center">
  <samp>Nº 1854 &nbsp; · &nbsp; NIGHT EXPRESS &nbsp; · &nbsp; I → YOU &nbsp; · &nbsp; ONE WAY</samp>
</p>

<p align="center">
  <strong><a href="https://www.bilibili.com/video/BV1NrCQzEEhy/">Watch on Bilibili</a></strong>
  &nbsp; · &nbsp;
  <strong><a href="https://www.youtube.com/watch?v=JWglPQm44Z8">Watch on YouTube</a></strong>
</p>

A red envelope slips from the White Dragon’s hand. Inside is a one-way ticket from **I** to **YOU**. By the time the train reaches the sea, three paper boats are trying to finish the same sentence.

_Unsent_ is an animated music video for **Sleepwalker** by akiaura, LONOWN and STM. The history of machine learning runs through the scenery. A ticket punch does Boolean arithmetic. A bridge carries the attention weights of a small language model trained on lyric fragments and invented continuations. Each time the voice catches, the type catches with it.

**3 min 32 s** &ensp;·&ensp; **60 fps** &ensp;·&ensp; **21 chapters** &ensp;·&ensp; [Render the film](#render-the-film) &ensp;·&ensp; [Read the mathematics](docs/mathematics.md) &ensp;·&ensp; [Inside the camera](docs/rendering.md)

## Along the line

| Time    | Look for                                                            | Follow the drawing                                                  |
| ------- | ------------------------------------------------------------------- | ------------------------------------------------------------------- |
| `00:10` | Only the fourth punch opens a tunnel.                               | [The truth table on the ticket](src/Scenes/Verse/TicketPress.swift) |
| `00:56` | A crease lifts two corners of a square away from the other two.     | [XOR in folded paper](src/Scenes/Interlude/XORFold.swift)           |
| `01:40` | The cables thicken as one word turns towards another.               | [Two heads of attention](src/Scenes/Interlude/Viaduct.swift)        |
| `02:12` | **YOU**, **TIME** and **HELP** cross the water under unequal sails. | [Three next-word probabilities](src/Scenes/Echo/Predictions.swift)  |
| `02:30` | A cheap first turn leads to an expensive detour.                    | [The cost of a detour](src/Models/Routes.swift)                     |
| `03:14` | A paper moth settles into the hand that let the letter go.          | [The last few millimetres](src/Scenes/Coda/Arrival.swift)           |

Swift draws every frame from paths, type and timed gestures. Core Graphics lays down the ink. Metal adds paper grain, halftone and the final colour grade. The [recorded model output](assets/decoder.json) travels with the source. Only [retraining](docs/mathematics.md#repeat-the-experiment) needs PyTorch.

## Render the film

Use a Mac with Metal 4, full Xcode and a TeX installation with LuaLaTeX and New Computer Modern. The [setup notes](docs/rendering.md#toolchain) cover fonts, Homebrew paths and the tested versions.

```sh
brew install bash meson ninja python@3.15 ffmpeg-full
```

**Without music**, start with the character sheet. This builds the renderer and draws the front, profile and back views in `build/white-dragon.png`.

```sh
meson setup build
meson compile -C build study
```

**With music**, point Meson at your local copy of the original stereo ALAC recording. The edit starts at sample zero and runs for exactly 212 seconds at 48 kHz. A different lead-in shifts the lip movements, cuts and subtitles.

```sh
song="/absolute/path/to/Sleepwalker.m4a"
meson configure build -Dmusic="$song"
meson compile -C build publish-sdr
```

For a new build directory, replace the `meson configure` line with `meson setup build -Dmusic="$song"`. The publish targets check the finished movies and replace the corresponding files in `film/` locally. The recording and movies stay outside Git.

| Edition                                        | Local file            | Picture                                    | Sound         |
| ---------------------------------------------- | --------------------- | ------------------------------------------ | ------------- |
| Viewing copy                                   | `film/unsent-sdr.mp4` | 1920 × 1080 · H.264 · BT.709               | AAC-LC        |
| [HDR master](docs/rendering.md#the-hdr-master) | `film/unsent-hdr.mp4` | 3840 × 2160 · AV1 Main 10-bit · BT.2020 PQ | Original ALAC |

English lyrics are drawn into the film. For Simplified Chinese, load [the separate ASS track](film/unsent.zh-Hans.ass) in a player with libass support. Both editions use the same timing and zero subtitle offset.

To work on a few seconds, [render a single frame or a strip](docs/rendering.md#check-a-shot). To follow the whole cut with sound, run `meson compile -C build review` and play `build/review.mp4`.

## Credits

**Film** · [romeoahmed](https://github.com/romeoahmed)<br>
**Music** · _Sleepwalker_ by akiaura, LONOWN and STM, with vocals by STM<br>
**White Dragon** · GPT-chan, original character design by [ZipZipPipe](https://space.bilibili.com/4168597), drawn for this film from [lmy414’s reference sheets](https://github.com/lmy414/ai-chan-sheets/tree/4a294d719f95c16ddb17a86fc8ec89d861864890) (02, standard proportions).

The turnarounds, expressions and costume sheets guided the redraw. ImageGen studies helped with poses, hands and fabric. The animated character lives in [Swift curves](src/WhiteDragon). The illustrated cover was made with ImageGen using the film’s drawings and frames.

_Where Rain Returns_ suggested keeping the picture and the measured sound on one clock. [mexicat’s treatment for _P(doom)_](https://github.com/mexicat/pdoom-video/blob/main/docs/TREATMENT.md) inspired the use of a recurring object and lettering that belongs to the world on screen.

## Licences

_Unsent_ © 2026 [romeoahmed](https://github.com/romeoahmed)

- **Software** · The source code, shaders, build files, tools, tests and model data are licensed under the [Apache License 2.0](LICENSE).
- **Creative work** · The original artwork, cover, choreography, edit and documentation are licensed under [CC BY-NC-SA 4.0](LICENSE-CONTENT). This includes the visual designs drawn by the Swift code.

The White Dragon was redrawn, recoloured and animated from [lmy414’s reference sheets](https://github.com/lmy414/ai-chan-sheets/blob/4a294d719f95c16ddb17a86fc8ec89d861864890/README.en.md#credits-and-license). Their additions are shared under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). ZipZipPipe retains the rights to the original character design.

Neither licence grants rights to the underlying character or to the music, recording or lyrics of _Sleepwalker_. This includes lyrics used in the film, subtitles and training examples.

---

<p align="center">
  We called the repository <code>unsend</code>.<br>
  We called the film <em>Unsent</em>.<br>
  Somewhere between <samp>I</samp> and <samp>YOU</samp>, we finally pressed <kbd>Send</kbd>.
</p>
