<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/logo-dark.svg">
    <img alt="milkymist-rs" src="docs/assets/logo-light.svg" width="560">
  </picture>
</p>

<p align="center">
  <b>The Milkymist One video synthesizer, rebuilt in Rust for modern GPUs.</b><br>
  Every original preset, the original arithmetic, now at 4K and 60 fps.
</p>

<p align="center">
  <img alt="License: GPL-3.0-only" src="https://img.shields.io/badge/license-GPL--3.0--only-blue">
  <img alt="Rust 1.85+" src="https://img.shields.io/badge/rust-1.85%2B-orange">
  <img alt="Platform: macOS (Metal)" src="https://img.shields.io/badge/platform-macOS%20(Metal)-lightgrey">
  <img alt="Version 0.3.2" src="https://img.shields.io/badge/version-0.3.2-purple">
</p>

![Six Flickernoise presets rendered by milkymist-rs](docs/assets/screenshots.jpg)

<sub>Rendered by this project (`mmrender`, feedback 1024², exact mode, built-in test signal).
Top: Geiss – Tornado · Rovastar & Idiot24-7 – Balk Acid · Aderrasi – Airs.
Bottom: Lekernel – Vibrant Plasma Streams · Rovastar – Hallucinogenic Pyramids · Geiss – Eggs.</sub>

> **Name.** "Milkymist" is a trademark of Sébastien Bourdeauducq. `milkymist-rs` is
> a working title for this independent, unofficial port and is not endorsed by
> M-Labs. See [Trademark](#trademark).

---

## Contents

- [What it is](#what-it-is)
- [Features](#features)
- [How it was ported](#how-it-was-ported)
- [Installation](#installation)
- [Runbook](#runbook)
- [Documentation](#documentation)
- [Project layout](#project-layout)
- [Development](#development)
- [Credits and attribution](#credits-and-attribution)
- [License](#license)

---

## What it is

The **Milkymist One** (2011) was an open-source hardware video synthesizer
made by the Milkymist project, which later became M-Labs. It ran **Flickernoise**,
a VJ application inspired by MilkDrop. You load a *patch*, a short program
in a MilkDrop-like language, and the box turns sound, MIDI, OSC, DMX and a
camera into live feedback visuals. The rendering ran in custom FPGA logic
(the Milkymist SoC). Its look comes from that hardware's arithmetic:
16-bit RGB565 colour, darkening that always rounds down, 6-bit bilinear
filtering and a table-based sine.

The hardware has been discontinued for years. **milkymist-rs** is a
desktop application that runs the original Flickernoise patches on a
modern GPU:

- **Exact mode** reproduces the FPGA's arithmetic bit for bit at the
  original 24 frames per second. It's the reference.
- **Smooth mode** is the default. It runs the same presets as designed and
  draws in-between frames for fluid 60 fps motion, with 10-bit colour at up
  to 8K feedback resolution.

## Features

- **All 123 shipped Flickernoise presets** parse, compile and run unchanged
  (`.fnp` patch language: per-frame and per-vertex equations, images, MIDI,
  OSC and DMX bindings).
- **Bit-exact rendering core.** The texture-mapping unit (TMU) and the
  floating-point unit (PFPU) of the Milkymist SoC are reimplemented as a
  CPU reference and as WGSL compute shaders. Tests prove the two produce
  identical pixels.
- **4K at 60 fps (Smooth mode).** Presets keep their original 24 Hz
  logic. Each displayed frame is a partial step toward the next original
  frame, so motion is continuous with no drift. 10-bit colour removes
  RGB565 banding while reproducing the hardware's fade.
- **Feedback resolution from 512² (original) to 8192²**, with optional HD
  softening to keep the original softness at high resolution, plus 4:3
  and 16:9 output modes.
- **Live performance app (Tauri).** It has a fullscreen output window and a
  control window with a library, mashups, live code editor, inspector and
  A/B compare.
- **Inputs:**
  - Audio from any CoreAudio device; the clock and analysis follow the original.
  - MIDI with Flickernoise's control semantics.
  - OSC on port 4444, compatible with the original `/patch`, `/osd`, `/variable` and `/midi` messages.
  - DMX in and out over Art-Net.
  - Camera (macOS AVFoundation) or still images and frame folders.
- **Everything is controllable.** There are 22 app-wide controls, all 74
  built-in parameters of every preset, and each preset's own controls,
  over MIDI and OSC, with a live monitor. See
  [`docs/CONTROLS.md`](docs/CONTROLS.md); a ready-made Max test patch is in
  [`tools/max/`](tools/max/).
- **Offline renderer** (`mmrender`) that writes presets to PNG frames, driven
  by a WAV file.

## How it was ported

The port was written from the original sources, not from screenshots. Each
subsystem of the Milkymist One was read in C or Verilog and translated
into Rust or WGSL, keeping the hardware's arithmetic.

| Original (C / Verilog) | What it does | In this project |
|---|---|---|
| Flickernoise `compiler/`, Milkymist `libfpvm` | Parses and compiles patches for the PFPU | `crates/fnp`: parser, compiler, evaluator |
| Milkymist SoC `cores/pfpu` (+ sine ROM) | Floating-point unit running per-frame and per-vertex code | `crates/fnp/src/math.rs` (PFPU arithmetic, `sin.rom` copied verbatim) |
| Flickernoise `renderer/analyzer.c`, `bandfilters.h` | Bass, mid and treble from 2,000-sample audio frames | `crates/mm-audio` |
| Milkymist SoC `cores/tmu2` | Texture-mapping unit: warp, darken, blend | `crates/mm-engine/src/tmu.rs` (CPU reference) + `shaders/tmu.wgsl` (GPU) |
| Flickernoise `renderer/raster.c`, `eval.c` | Frame assembly: warp, video echo, image and video layers | `crates/mm-engine/src/plan.rs` |
| Flickernoise `renderer/wave.c`, `line.c` | Waveforms, borders, motion vectors | `crates/mm-engine/src/overlay.rs` + `shaders/overlay.wgsl` |
| Flickernoise `renderer/stimuli.c`, `sampler.c` | MIDI semantics, audio clock | `crates/mm-live` |
| Flickernoise GUI (MTK) | Control screens | `app/` (Tauri: Rust + HTML/JS) |

The method:

1. **A CPU reference first.** Every pixel rule of the hardware is written
   once in plain Rust (`pixel.rs`, `tmu.rs`), integer for integer, then
   checked against the Verilog.
2. **GPU second, proven equal.** The same rules run as wgpu compute
   shaders. `gpu_matches_cpu` renders real presets on both and requires
   identical output, bit for bit, at 512² and at high resolution.
3. **The presets are the regression suite.** All 123 are parsed,
   compiled and rendered in the tests.
4. **Modern additions stay outside the reference.** High resolution,
   softening, 10-bit colour and smooth frames are separate, measured
   layers. Exact mode stays bit-exact. Smooth mode is compared against it
   for every preset (median difference 0.6/255 per channel).

How a frame is built, every fidelity rule and how smooth mode works are
explained in [`docs/ENGINE.md`](docs/ENGINE.md). The live app's threads,
clock and inputs are covered in [`docs/LIVE.md`](docs/LIVE.md).

```text
sound ─▶ 2,000-sample frames ─▶ analyzer ─▶ bass · mid · treb ┐
MIDI · OSC · Art-Net ─▶ variables                             ├─▶ .fnp program (per frame, per vertex)
camera · images ─▶ video / image layers                       ┘            │
                                                                           ▼
          feedback ──warp + darken (TMU)──▶ feedback ──waveforms──▶ + layers ──▶ screen ──▶ output window
             ▲                                                                       (Smooth: in-between
             └───────────────────────── next frame ◀─────────────────────────────    views at 60 fps)
```

## Installation

### Requirements

| | |
|---|---|
| **Computer** | Mac with Apple Silicon (M1 or newer) recommended; macOS 11 or newer |
| **Rust** | 1.85 or newer, from [rustup.rs](https://rustup.rs) |
| **Xcode Command Line Tools** | For the camera bridge: `xcode-select --install` |
| **Disk** | About 5 GB for the build |
| **Linux** | Builds and passes all tests (Vulkan). Packages needed: `libwebkit2gtk-4.1-dev libgtk-3-dev librsvg2-dev libayatana-appindicator3-dev libasound2-dev`. No live camera. |
| **Windows** | Not tested |

### Steps (macOS Terminal)

Run each command in the regular **Terminal** app, one at a time.

1. **Install Rust** (skip if `cargo --version` prints 1.85 or newer):

   ```bash
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   ```

   Then open a new Terminal window.

2. **Get the code:**

   ```bash
   git clone https://github.com/<your-account>/milkymist-rs.git ~/milkymist-rs
   ```

   ```bash
   cd ~/milkymist-rs
   ```

3. **Run the tests.** The first build takes 10–15 minutes:

   ```bash
   cargo test --workspace --release
   ```

   Expect every block to end in `test result: ok.` and no `FAILED`.

4. **Start the app:**

   ```bash
   cargo run --release -p milkymist-app
   ```

   Two windows open: **Output** (the visuals, starting with Geiss – Tornado)
   and **Controls**. When macOS asks whether Terminal may use the
   microphone, click **Allow**.

5. **Optional: build a double-clickable app and disk image.**

   ```bash
   cargo install tauri-cli --version "^2" --locked
   ```

   ```bash
   cargo tauri build
   ```

   The results are `target/release/bundle/macos/Milkymist RS.app` and a
   `.dmg` next to it. The build is ad-hoc signed and not notarized. The
   first time, macOS may refuse to open it: go to **System Settings →
   Privacy & Security → Open Anyway**.

The full guide covers packaging, performance measurement, offline
rendering and every connection: [`docs/GUIDE.md`](docs/GUIDE.md).

## Runbook

### Daily operation

| Task | How |
|---|---|
| Start | `cargo run --release -p milkymist-app`, or open `Milkymist RS.app` |
| Choose a preset | Click it in **Library**. Or use **→ / Space** for next and **←** for previous (control window focused), MIDI Program Change, or OSC `/patch n` |
| Blackout | **B**, CC 80, or `/mm/blackout` |
| Fullscreen on the projector | Left column → Output → choose the display → **Send to display**. **F** toggles fullscreen |
| Sound input | Inputs tab → Audio input; adjust gain until the bass meter moves on kicks |
| Camera | Inputs tab → Video input → Camera. Allow camera access. Use a preset tagged **CAM**, or raise Camera mix (CC 76) |
| Smooth or original motion | Render tab → Motion: **Smooth** (60 fps, 10-bit) or **Exact** (24 fps, bit-exact) |
| Resolution | Render tab → Feedback size (512 = original … 4096 = 4K … 8192) |
| Auto-switch presets | **A**, or Control tab → Auto-switch |
| Quit | Close the Controls window |

### Health check

- **Status line** (bottom of the Controls window): it shows the mode, frames
  per second and **work** against the budget (16.7 ms at 60 fps, 41.7 ms in
  Exact mode). "⚠ over budget" means the computer can't keep up at this
  feedback size.
- **Terminal diagnostics:** start the app with
  `MILKYMIST_LOG_STATUS=1 cargo run --release -p milkymist-app` to print a
  status line every second, plus every warning and error.
- **Benchmark every preset at 4K:**
  `cargo run --release -p mm-live --example bench -- 4096 120 > bench-4096.csv`.
  In the `pct_of_60fps` column, under 100 holds 60 fps.

### Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Visuals don't react to sound | Microphone permission, or the wrong input | System Settings → Privacy & Security → Microphone: allow Terminal or Milkymist RS. Then Inputs tab: pick the device and raise the gain |
| Camera shows nothing | Permission, video input off, or the preset has no camera layer | Allow camera access. Inputs → Video input → Camera. Use a CAM preset or raise Camera mix (CC 76) |
| Camera image is white | Camera presets *add* the image every frame | Expected; the original did the same. Use a darker scene or lower Camera mix |
| "Smooth mode failed on this computer…" | A GPU error in Smooth mode; the app switched to Exact | Copy the message and the Terminal output into an issue |
| Output window grey or frozen | Rendering stopped | Look at the control window's messages and the Terminal; errors are reported there |
| "⚠ over budget", choppy motion | Feedback size too large for this GPU | Render tab → a smaller feedback size (4096 → 2048) |
| MIDI does nothing | Device not enabled, or wrong channel or CC | Control tab → enable the device. The monitor shows every message and where it went. Check [`docs/CONTROLS.md`](docs/CONTROLS.md) |
| OSC does nothing | Port 4444 in use, or the firewall | Quit other copies of the app; allow incoming connections. The Control tab monitor shows OSC as it arrives |
| "App can't be opened" | Not notarized | System Settings → Privacy & Security → **Open Anyway** |
| Start over with default settings | Saved settings | Quit, delete `~/Library/Application Support/org.milkymist-rs.player/config.json`, restart |

### Releasing a build

1. Update the version in `Cargo.toml` and `app/src-tauri/tauri.conf.json`,
   and add an entry to `CHANGELOG.md`.
2. Run `cargo fmt --all --check`,
   `cargo clippy --workspace --all-targets -- -D warnings` and
   `cargo test --workspace --release`. All must pass.
3. Run `cargo tauri build`.
4. Record what was tested where in `VALIDATION.md`.
5. Commit and push, then tag the release and push the tag (regular Mac Terminal),
   for example `git tag v0.3.2` and then `git push origin v0.3.2`. GitHub Actions
   (`.github/workflows/release.yml`) checks the tag matches the app version, runs
   the tests, builds the Apple silicon `.dmg` and publishes it as a GitHub
   Release, which is where the website's download link points.
6. To distribute outside your own machines, sign with an Apple Developer ID
   and notarize. Ship the source code with the build (GPLv3) and review the
   preset and trademark notes in [`NOTICE.md`](NOTICE.md).

## Documentation

| Document | Contents |
|---|---|
| [`docs/GUIDE.md`](docs/GUIDE.md) | Full user guide: install, run, package, measure, every input and output |
| [`docs/CONTROLS.md`](docs/CONTROLS.md) | Every MIDI CC and OSC address, with ranges (generated from the code) |
| [`docs/ENGINE.md`](docs/ENGINE.md) | How a frame is rendered; every fidelity rule; smooth mode and 10-bit colour |
| [`docs/LIVE.md`](docs/LIVE.md) | The live app: threads, clock, inputs, windows |
| [`tools/max/`](tools/max/) | Max/MSP test patch with a slider for every control |
| [`VALIDATION.md`](VALIDATION.md) | What was tested, on which platform, with what result |
| [`CHANGELOG.md`](CHANGELOG.md) | Release history |
| [`NOTICE.md`](NOTICE.md) | Authors, third-party material, presets, trademark |

## Project layout

```text
crates/
  fnp/         patch language: parser, compiler, PFPU arithmetic, evaluator
  mm-audio/    audio analysis (bass / mid / treb), test signals
  mm-engine/   rendering: CPU reference, wgpu compute engine, shaders, presenter
  mm-live/     live runtime: clock, audio/MIDI/OSC/Art-Net/camera, settings
  mmrender/    offline renderer to PNG
app/
  src-tauri/   desktop app (Rust): windows, commands, packaging
  src/         control window (HTML/CSS/JS, no build step)
presets/       the 123 Flickernoise presets (incl. attic/ and demo/)
docs/          guides and design documents; assets/ holds the logo and screenshots
tools/         Max test patch, logo generator
```

## Development

```bash
cargo fmt --all --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace --release            # MM_REQUIRE_GPU=1 makes GPU tests mandatory
cargo run -q -p mm-live --example controls_list > docs/CONTROLS.md   # after changing controls
cargo run --release -p mm-live --example smooth_check                 # Smooth vs Exact, every preset
python3 tools/logo/make_logo.py                                       # regenerate the logo
```

CI (`.github/workflows/ci.yml`) runs formatting, lints and all tests on
Linux with a software Vulkan GPU, and builds, tests and packages on macOS.

Rules for changes:
- `tmu.rs`/`pixel.rs` and their shaders are a pair: change both, and
  `gpu_matches_cpu` must stay green.
- New settings get a default in `crates/mm-live/src/settings.rs`.

## Credits and attribution

milkymist-rs exists because of the people who designed, built and
documented the Milkymist One and its software. All of the following were
used in this project.

### Original hardware and software

| Work | Authors | License | Used for |
|---|---|---|---|
| [Flickernoise](https://github.com/m-labs/flickernoise) | Sébastien Bourdeauducq and contributors, including Werner Almesberger (patch compiler, MIDI) | GPLv3 | Patch language, renderer, audio analysis, MIDI/OSC behaviour |
| [Milkymist SoC](https://github.com/m-labs/milkymist) | Sébastien Bourdeauducq and contributors | GPLv3 (gateware, software), FDL (docs) | TMU and PFPU arithmetic (`cores/tmu2`, `cores/pfpu`), `libfpvm`, PFPU sine ROM |
| [Milkymist One / M-Labs](https://m-labs.hk/misc/m1/) | M-Labs (formerly the Milkymist project) | — | The original instrument this project reproduces |
| [M-Labs legacy website and Milkymist wiki](https://git.m-labs.hk/M-Labs/web-legacy) | M-Labs and wiki contributors | see source | Flickernoise user manual, OSC messages, product documentation |
| [MilkDrop](https://www.geisswerks.com/milkdrop/) | Ryan Geiss | see MilkDrop | The visual language and warp equations Flickernoise was built on |
| [projectM](https://github.com/projectM-visualizer/projectm) 1.2.0 | projectM contributors | LGPL-2.1 | Waveform styling (`wave.c`, via Flickernoise) |
| GD graphics library | Thomas Boutell and contributors | GD license | Thick line drawing and clipping (`line.c`, via Flickernoise) |

Data copied verbatim: `crates/fnp/src/sin.rom` (Milkymist SoC,
`cores/pfpu/roms/`) and `crates/mm-audio/src/bandfilters.h` (Flickernoise,
`src/renderer/`).

### Presets

The 123 presets in `presets/` are those shipped with Flickernoise. Most
were converted from MilkDrop presets made by **Geiss, Krash, Rovastar,
Aderrasi, Illusion, Idiot24-7, Unchained, fiShbRaiN, EvilJim, Fvese, Che,
Bmelgren, Rozzor, Telek, Zylot, Philpraxis, Jeremie, nil** and others. They were
adapted for the Milkymist One by **Sébastien Bourdeauducq (Lekernel)**,
**Werner Almesberger** and Milkymist contributors. Each author is credited in
the file name. The images `m_logo.png` and `pleiades.jpg` come with them.
Review the presets' redistribution terms before bundling them in a
commercial release.

### Third-party material in this repository

| Material | Source | License |
|---|---|---|
| `crates/mm-engine/data/DejaVuSans.ttf` (on-screen text) | [DejaVu fonts](https://dejavu-fonts.github.io/), derived from Bitstream Vera (the font Flickernoise used) | Bitstream Vera license + public domain |
| `crates/mm-live/src/macos_camera.m` (camera bridge) | Junkpile example 14, © 2026 schwwaaa | MIT |
| Logo lettering (`docs/assets/logo-*.svg`, outlined) | [Inter](https://rsms.me/inter/) by Rasmus Andersson | SIL Open Font License 1.1 |

### Rust libraries

| Crate | Purpose | License |
|---|---|---|
| [wgpu](https://github.com/gfx-rs/wgpu), naga | GPU access (Metal, Vulkan), WGSL shaders | MIT OR Apache-2.0 |
| [Tauri](https://github.com/tauri-apps/tauri) | Desktop app windows and packaging | Apache-2.0 OR MIT |
| [cpal](https://github.com/rustaudio/cpal) | Audio input | Apache-2.0 |
| [midir](https://github.com/Boddlnagg/midir) | MIDI input | MIT |
| [rosc](https://github.com/klingtnet/rosc) | OSC | MIT/Apache-2.0 |
| [rfd](https://github.com/PolyMeilex/rfd) | File and folder dialogs | MIT |
| [fontdue](https://github.com/mooman219/fontdue) | On-screen display text | MIT OR Apache-2.0 OR Zlib |
| [png](https://github.com/image-rs/image-png), [jpeg-decoder](https://github.com/image-rs/jpeg-decoder) | Images | MIT OR Apache-2.0 |
| [hound](https://github.com/ruuda/hound) | WAV input for offline rendering | Apache-2.0 |
| [bytemuck](https://github.com/Lokathor/bytemuck), [pollster](https://github.com/zesterer/pollster), [serde](https://github.com/serde-rs/serde), [serde_json](https://github.com/serde-rs/json), [clap](https://github.com/clap-rs/clap), [anyhow](https://github.com/dtolnay/anyhow) | Plumbing | MIT / Apache-2.0 / Zlib |

All are compatible with distribution under GPLv3. Their own dependencies
are listed by `cargo tree`, and `cargo about` can generate a complete
license report for a release.

### Trademark

"Milkymist" is a trademark of Sébastien Bourdeauducq. This project is
independent and not affiliated with or endorsed by M-Labs. The name
`milkymist-rs` describes what the code is: a Rust port of Milkymist
software. Choose a different product name, or get permission, before
publishing a product under the Milkymist name. The logo is original and
does not use Milkymist or M-Labs artwork.

## License

**GPL-3.0-only.** See [`LICENSE`](LICENSE).

This project is a translation of Flickernoise and the Milkymist SoC, both
GPLv3, so it is distributed under the same license. You may sell builds;
anyone who receives a build is entitled to its complete source code under
the GPLv3. Full attribution details are in [`NOTICE.md`](NOTICE.md).
