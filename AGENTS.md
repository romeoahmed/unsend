# Working on Unsent

This repository builds a music video on macOS. Follow [the setup guide](README.md#render-the-film) once. Without the recording, `meson setup build` still enables the character sheet, still frames and tests. See [the render targets](docs/rendering.md#choose-a-render) for the difference between a preview and a local release.

## Where to edit

- Keep code, comments and documentation in English. When the vocal timing changes, check [the score](src/Timeline/Score.swift), [mouth shapes](src/WhiteDragon/Diction.swift), on-screen lettering and [Chinese subtitles](film/unsent.zh-Hans.ass) together.
- Change cuts, chapters and shutters in [Edit.swift](src/Timeline/Edit.swift). Derive motion from the supplied time. Workers draw frames out of order and may sample the same gesture on both sides of a frame.
- Put shot-specific drawing in `src/Scenes/` and shared character poses in `src/WhiteDragon/`. Use the same joint transform for a prop and the hand that touches it.
- Keep [equation pages](assets/equations.tex) in [enum order](src/Drawing/Equations.swift). The trained values come from [train.py](tools/train.py). Ordinary renders read the checked-in JSON.
- Give new Swift files unique basenames within their target and list them in the relevant `meson.build`. Keep [the Metal inputs](src/Camera/Grade.metal) aligned with [the Swift bindings](src/Camera/ColorGrader.swift).

## Check the change

[Format touched files](docs/rendering.md#editing-the-source). After code or timing changes, run `meson test -C build --print-errorlogs`. For artwork, [inspect the affected frames](docs/rendering.md#check-a-shot). Run `meson compile -C build review` and play `build/review.mp4` with sound to judge cuts, gestures and text placement. Documentation edits need no render.

Keep intermediates in `build/` and movies local. The only tracked image is `film/cover-16x9.png`. The `preview` target writes to `build/`. The `publish-sdr` target checks and replaces `film/unsent-sdr.mp4`. Run 4K movie targets (`negative`, `master`, `publish-hdr` or `publish`) only when requested and after reviewing the 1080p cut.
