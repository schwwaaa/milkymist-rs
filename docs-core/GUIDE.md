# milkymist-rs — User guide

The complete guide: install, run, package, measure, and every input and
output. For an overview of the project see the [README](../README.md).

All commands are typed in the **regular macOS Terminal app**, from the
project folder (the folder with `Cargo.toml` in it).

## 1. What does this demonstrate?

* A complete port of the Flickernoise patch language: all **123** shipped
  presets parse, compile and run.
* The Milkymist frame pipeline as wgpu **compute shaders** that reproduce
  the FPGA's texture-mapping unit bit for bit, with a CPU reference and
  tests proving the GPU output identical to it.
* A live performance app in the shape of the original: audio-clocked 24 fps
  rendering, MIDI controls with Flickernoise's exact semantics, OSC on port
  4444, DMX in/out (now over Art-Net), camera input, on-screen display.

## 2. Why does this exist?

The Milkymist One (2011) is discontinued. Its look comes from very specific
arithmetic: 16-bit RGB565 colour, darkening that always rounds down, 6-bit
bilinear weights, a table-based sine. A generic "MilkDrop-like" renderer
with float textures looks noticeably different. This project keeps that
arithmetic, adds modern resolution, and runs on a laptop.

## 3. Who owns what?

| Concern | Owner |
|---|---|
| Patch language | `crates/fnp` |
| Audio analysis (bass/mid/treb) | `crates/mm-audio` |
| Rendering (CPU reference + GPU engine, presenter) | `crates/mm-engine` |
| Live runtime: clock, inputs, patch switching, render thread | `crates/mm-live` |
| Desktop app: windows, settings, UI | `app/src-tauri` (Rust), `app/src` (HTML/JS/CSS) |
| Offline rendering to PNG | `crates/mmrender` |

## 4. Signal flow

```text
mic / line in ─▶ audio_in ─▶ 2,000-sample frames (1/24 s) ─▶ analyzer ─▶ bass, mid, treb
MIDI, OSC, Art-Net ─▶ patch variables          camera / images ─▶ video layer
                              │                                       │
 .fnp preset ─▶ fnp::Program (per-frame, per-vertex) ─▶ Planner ─▶ GpuEngine (wgpu)
                                                                      │
                     feedback ─warp+darken─▶ feedback ─waves─▶ + layers ─▶ screen
                                                                      │
                                   output window (Metal) ◀─ Presenter ┘
```

Details: [`docs/ENGINE.md`](ENGINE.md) (one frame, every fidelity
rule) and [`docs/LIVE.md`](LIVE.md) (threads, clock, inputs, app).

## 5. Which files matter?

| Path | What it is |
|---|---|
| `crates/fnp/src/parser.rs`, `program.rs`, `math.rs` | `.fnp` grammar, evaluator, PFPU arithmetic |
| `crates/mm-engine/src/tmu.rs`, `pixel.rs` | **Reference** texture-mapping unit and pixel rules |
| `crates/mm-engine/src/shaders/*.wgsl` | The same on the GPU, plus blur and present |
| `crates/mm-engine/src/plan.rs` | Per-frame decisions: decay, layers, aspect, OSD, softening |
| `crates/mm-live/src/runtime.rs` | The live render loop |
| `crates/mm-live/src/controls.rs` | MIDI control semantics (port of `stimuli.c`) |
| `crates/mm-live/src/{audio_in,midi,osc,artnet,camera}.rs` | Inputs |
| `app/src-tauri/src/main.rs` | Windows and every UI command |
| `app/src/app.js` | The control window |
| `app/src-tauri/tauri.conf.json` | App name, bundle, icons, macOS permissions |
| `presets/` | The 123 original Flickernoise presets |
| `crates/mm-live/src/global.rs` | App-wide controls (MIDI CC + `/mm/`) |
| `crates/mm-live/src/params.rs` | Preset parameters: all 74 built-ins of every preset (MIDI ch 16 + `/param/`) |
| `docs/CONTROLS.md` | Every MIDI CC and OSC address (generated: `cargo run -p mm-live --example controls_list > docs/CONTROLS.md`) |
| `tools/max/` | Max test patch: every MIDI CC and OSC address the app listens to, generated from docs/CONTROLS.md |

## 6. Install, run, build (macOS)

Everything below is typed in the **regular macOS Terminal app** (not in a
Claude Code session), one command per step.

### A. One-time setup

1. Check that Rust is installed:

   ```bash
   cargo --version
   ```

   Expect `cargo 1.85.0` or newer. If the command is not found, install
   Rust from <https://rustup.rs>, then open a new Terminal window.

2. Get the project and go into its folder. From GitHub:

   ```bash
   git clone https://github.com/<your-account>/milkymist-rs.git ~/milkymist-rs
   ```

   ```bash
   cd ~/milkymist-rs
   ```

   (From a zip instead: unzip it and `cd` into the `milkymist-rs` folder.)

   Expect no output. `ls` should now show `README.md`, `Cargo.toml`, `app`, `crates`, `presets`.

### B. Check everything works

3. Run the tests (the first run downloads and compiles everything; allow
   10–15 minutes):

   ```bash
   cargo test --workspace --release
   ```

   Expect about a dozen blocks ending in `test result: ok.` and no
   `FAILED`. The GPU tests print `GPU: Apple M… (Metal)`.

### C. Run the app

4. Start it:

   ```bash
   cargo run --release -p milkymist-app
   ```

   Expect two windows: **Milkymist RS · Output** (the visuals, starting
   with "Geiss - Tornado" and its name fading in at the bottom) and
   **Milkymist RS · Controls**. macOS asks whether **Terminal** may use the
   microphone: click **Allow**. (When started from Terminal, macOS asks on
   Terminal's behalf. The packaged app in step 7 asks for itself.)

5. Try it:
   * Click any preset in the Library list: the output changes.
   * Play music near the Mac or into its audio input: the bass/mid/treb
     meters move and the visuals react.
   * Press → and ← (control window focused) to step through presets,
     **F** for fullscreen, **B** for blackout.
   * Render tab → **Motion**: *Smooth* (60 fps, the default) or *Exact*
     (the original 24 fps). Switch while watching Tornado: Exact judders,
     Smooth flows; the shapes are the same.
   * Render tab → Feedback size: **4096 (4K)** is the default for new
     installs. If you ran an earlier version, your saved size (e.g. 512)
     is kept: choose 4096 there. Tick **HD softening** to keep the 512
     softness at 4K.
   * To quit, close the Controls window.

   For diagnostics, start it as
   `MILKYMIST_LOG_STATUS=1 cargo run --release -p milkymist-app`: it prints
   one status line per second (mode, fps, work per frame against its
   budget, preset, audio level).

### D. Make a double-clickable app

6. Install the Tauri packager (once, about 5 minutes):

   ```bash
   cargo install tauri-cli --version "^2" --locked
   ```

   Expect `Installed package tauri-cli v2.… (executable cargo-tauri)`.

7. Build the app and disk image:

   ```bash
   cargo tauri build
   ```

   Expect, at the end, two paths:
   `target/release/bundle/macos/Milkymist RS.app` and
   `target/release/bundle/dmg/Milkymist RS_0.3.2_aarch64.dmg`.
   macOS may ask whether Terminal may control Finder (used to lay out the
   disk image). Click **Allow**.

8. Open it:

   ```bash
   open "target/release/bundle/macos/Milkymist RS.app"
   ```

   The build is **ad-hoc signed, not notarized**. If macOS says it "cannot
   be opened" or "cannot verify the developer": open **System Settings →
   Privacy & Security**, scroll down and click **Open Anyway**, then open it
   again. The app asks for microphone access, and for camera access the
   first time you choose Inputs → Video input → Camera.

### E. Measure performance on your Mac

The status line at the bottom of the control window shows, live: the
mode, the frame rate, **work** (milliseconds per displayed frame spent
rendering, against the budget: 16.7 at 60 fps, 41.7 in exact mode; "⚠ over
budget" appears if it's exceeded) and **skipped** (exact mode: audio
frames the renderer couldn't keep up with; it should not rise). To measure
every preset at once:

10. In the regular Terminal, in the project folder (takes a few minutes):

    ```bash
    cargo run --release -p mm-live --example bench -- 4096 120 > bench-4096.csv
    ```

    Expect `GPU: Some("Apple M…")` and then nothing until it finishes
    (several minutes at 4096). `bench-4096.csv` has one line per preset.
    The columns that answer "does it hold 4K at 60?" are the last two:
    `frame60_us` (average cost of one displayed frame in smooth mode, in
    microseconds) and `pct_of_60fps` (that against the 16,667 µs a 60 fps
    frame may take: **under 100 holds 60 fps**, under 50 leaves room for
    a 120 Hz display). The others break it down: per-frame equations,
    per-vertex grid, planning, overlay shapes, `gpu_us` (one full original
    frame on the GPU) and `between_us` (one in-between view). Replace
    `4096` with `2048` or `8192` to test other sizes; `BENCH_EXACT=1` in
    front measures the original RGB565 mode.

### F. Offline rendering (no window)

11. Render a preset to PNG frames, one per second:

   ```bash
   cargo run --release -p mmrender -- "presets/Geiss - Tornado.fnp" --seconds 10 --every 24 --out out/tornado
   ```

   Expect `Done: 10 PNGs in out/tornado`. `--audio file.wav` drives it with
   your music; `--texsize 2048 --width 3840 --height 2160` renders 4K;
   `--video still.png` or `--video frames/` stands in for the camera.
   `cargo run --release -p mmrender -- --help` lists all options.

## 7. What should be visible when it works?

In **Exact** mode at 512 the output looks like a Milkymist One: banded
RGB565 colour, fast-dying trails, crunchy single-pixel waveforms, 24 fps.
In **Smooth** mode (default) the same presets move fluidly at 60 fps,
without colour banding; trails fade as on the original. At 4096 lines are
finer and the picture sharper; with HD softening it regains the 512
softness. Like the original, there is one picture: the output window (the
control window shows no preview, so no GPU time goes to a second copy).

To check that smooth mode matches the original on every preset (writes
pictures to `smooth-check/`; see `docs/ENGINE.md` → Smooth mode):

```bash
cargo run --release -p mm-live --example smooth_check
```

## 8. Connection routing: every input and output

```text
 Sound ──────────────┐            ┌───────────────── Milkymist RS ────────────────────┐
  mic / line in      ├─ CoreAudio ─▶ audio clock (24 fps) → bass · mid · treb          │
  BlackHole (any app)┘            │                                                   │
                                  │   ┌─ App-wide controls ── CC 70–91 (any ch)  /mm/<id>
 MIDI ── USB controller ┐         │   ├─ Preset parameters ── ch 16, CC 1–74      /param/<name>
         IAC (Max, Live)┴ CoreMIDI ─▶ ├─ Preset's named ctrls ─ its own CCs       /preset/<control>
                                  │   └─ Preset select ────── Program Change      /patch n
 OSC ─── UDP :4444 ─────────────── ▶  (same four routes, plus /osd text, /variable, /midi)
                                  │                                                   │
 DMX in ─ Art-Net UDP :6454 ─────── ▶ idmx1–8 (presets that read them; tag DMX)      │
 Camera ─ AVFoundation / file ───── ▶ video_a layer (CAM presets, or Camera mix)     │
                                  │                                                   │
                                  │ ──▶ Output window → projector (Send to display)   │
                                  │ ──▶ DMX out: dmx1–8 → Art-Net UDP :6454           │
                                  └───────────────────────────────────────────────────┘
```

Every route is live in the **Control** tab: the monitor lists every MIDI
and OSC message that arrives and exactly where it went (or why nothing
happened). The complete list of numbers and addresses is
[`docs/CONTROLS.md`](CONTROLS.md), generated from the app's code.

### 8.1 What MIDI and OSC can reach (every preset)

| Layer | What | MIDI | OSC |
|---|---|---|---|
| **App-wide controls** | Picture: zoom, rotation, move X/Y, trails, waveform, camera mix, echo. Presets: previous, next, blackout, show title, reset parameters. App: auto-switch, interval, random, titles, HD softening, A/B compare, aspect, feedback size, audio gain | CC 70–91, any channel (change per control: type a CC or **Learn**) | `/mm/<id>`, 0.0–1.0; buttons: > 0.5 or no value |
| **Preset parameters** | All 74 built-in variables of the playing preset: zoom, rot, decay, wave colours/shape, borders, motion vectors, echo, warp, q1–q8, image and camera layers, DMX out | **Channel 16**, CC *n* = parameter *n* (same numbers on every preset) | `/param/<name>`, 0.0–1.0 across the range; `/param/reset` |
| **A preset's named controls** | Only the 4 presets that declare them (demo/raindance, demo/wheel, demo/pacman, Rain Dance RMX) | The CCs the preset declares | `/preset/<control>` |
| **Preset selection** | Play Library entry *n* (0 = first) | Program Change | `/patch n` |

What a parameter knob does depends on the preset, and the Control tab
says which for each one. **Starting value** means the preset adjusts the
parameter relative to itself, so the knob moves its base and the
animation continues. **Overrides** means the preset overwrites it every
frame, so the knob replaces the result. Moved parameters go back to the
preset's values on preset change or **Reset**.

### 8.2 MIDI from a hardware controller

1. Plug the controller in (USB).
2. In the app: **Control** tab › section 1a › **Rescan devices**. The
   controller's name appears with **connected**. (Untick "Listen to all
   devices" to choose specific ones.)
3. Move a control: the monitor shows e.g. `ch 1 · CC 7 = 90 → …`.
4. To put a knob on an app-wide control: section 3, click **Learn** on
   e.g. *Zoom*, move the knob. To reach preset parameters directly, set
   the controller to send on **channel 16**: CC 8 is `zoom`, CC 9 is
   `decay`, … (section 4 shows the numbers).

### 8.3 MIDI from Max, Ableton Live or another app on the same Mac

1. Open **Audio MIDI Setup** (Applications › Utilities) › Window › Show
   MIDI Studio › double-click **IAC Driver** › tick **Device is online** ›
   Apply.
2. In the app: Control tab › **Rescan devices** → "IAC Driver Bus 1 ·
   connected".
3. In the other app, send MIDI to *IAC Driver Bus 1*. In Max:
   `tools/max/milkymist-test.maxpat` (steps in `tools/max/README.md`).

### 8.4 OSC from Max, TouchOSC or another computer

1. In the app: Control tab › section 1b: OSC on, port **4444** (default).
2. Same Mac: send to `127.0.0.1` port 4444.
3. Another computer or a tablet: send to this Mac's address
   (System Settings › Wi-Fi › Details › IP address), port 4444. The first
   time, macOS may ask whether the app may accept incoming connections:
   click **Allow**.
4. Addresses: `/mm/<id>`, `/param/<name>`, `/preset/<control>`, `/patch n`,
   `/osd text`. Values 0.0–1.0.

### 8.5 Sound

The input chosen in **Inputs › Audio input** (default: the system input)
drives everything: the frame clock and bass/mid/treb. To feed sound from
another app (Ableton, Spotify) instead of a microphone, install a virtual
audio device such as BlackHole, send the app's output to it, and choose it
as the input. **Audio gain** (Inputs tab, or `/mm/gain`) scales the level.

### 8.6 DMX over Art-Net (lighting desks, DMX nodes)

* **In:** Inputs › DMX: tick *Receive*, choose the universe (default 0)
  and which 8 channels (default 1–8) become `idmx1`–`idmx8`. Presets tagged
  **DMX** use them.
* **Out:** tick *Send*: each frame `dmx1`–`dmx8` (set by presets, or by
  parameters 56–63) go to the chosen universe, starting channel and
  address (default broadcast 255.255.255.255), UDP port 6454.

### 8.7 Camera and video

Inputs › Video input: **Camera** (macOS asks for permission once), a still
image, or a folder of numbered frames. Presets tagged **CAM** mix it in on
their own. On any other preset, raise **Camera mix** (CC 76, `/mm/camera`)
or parameter `video_a`.

### 8.8 Output to a projector

Left column › Output: choose the display, **Send to display** (moves the
output window there, fullscreen). **F** toggles fullscreen. Render tab:
feedback size, aspect (stretch / 4:3 with bars / 4:3 cropped), HD
softening, A/B compare.

### 8.9 The control window

**Keys** (not while typing in a field): → or Space next · ← previous ·
**B** blackout · **F** fullscreen · **A** auto-switch · **T** show title ·
⌘/Ctrl+Enter apply editor code.

| Tab | What it does |
|---|---|
| Library | Click to play; ⌘-click several + **Mashup selected**; double-click or **Edit** opens the editor; **Add folder…** adds your preset folders. Tags mark extra inputs a preset uses: CAM, IMG, DMX. |
| Control | MIDI devices, OSC port, the MIDI + OSC monitor, app-wide controls, the playing preset's 74 parameters (with sliders), its named controls. |
| Editor | Edit `.fnp` code; **Apply** (⌘+Enter) plays it, errors show with line numbers; **Live** re-applies as you type; **Save** writes to `~/Documents/Milkymist RS Presets/`. |
| Inspector | Every per-frame value of the playing preset, live. |
| Inputs | Audio input and gain; Art-Net DMX in/out; video input. |
| Render | Motion (Smooth 60 fps / Exact 24 fps), feedback size, HD softening, A/B compare, aspect, math mode. |

## 9. Known errors and limitations

* **Camera presets need dark scenes.** The camera is *added* into the
  feedback every frame at 70–80 %, so bright backgrounds saturate to white
  within a few frames. The original behaves the same way.
* **Live camera is macOS-only.** Elsewhere, use a still or frame folder.
* **Keyboard shortcuts work when the control window is focused**, not the
  output window.
* **Cost grows with the pixel count** (8192² is 4× 4096²). Measure with
  the `bench` example (§6 E) before relying on 8192 at 60 fps.
* **Smooth mode adds one original frame (42 ms) of delay** between sound
  and picture: the frames shown in between need to know where the next
  original frame goes. Exact mode has no such delay.
* **Smooth mode is not bit-identical to the hardware** (exact mode is):
  10-bit colour keeps faint trails that RGB565 rounds to black, so a few
  presets look slightly brighter in their darkest areas (worst measured:
  +32 % average brightness on Balk Acid; median +5 %).
* **PFPU emulation:** add/subtract truncate exactly; the hardware kept one
  guard digit, so the last bit can rarely differ (`docs/ENGINE.md` →
  Assumptions).
* **Not notarized.** See step 8. Distribution outside your own machines
  needs an Apple Developer ID (see `docs/LIVE.md` and NOTICE).
* **Not runtime-tested on macOS by the author of this build.** See
  `VALIDATION.md` for exactly what was tested where.

## 10. What is safe to change next?

* UI (`app/src`): freely; it only calls commands.
* New settings: add a defaulted field in `crates/mm-live/src/settings.rs`.
* `tmu.rs`/`pixel.rs` and `shaders/tmu.wgsl` are a pair: change both, then
  run `cargo test -p mm-engine --release`. `gpu_matches_cpu` fails if
  they disagree.
* Anything that changes rendering must keep `cargo test` green; the presets
  are the regression suite.

## Validation

See [`VALIDATION.md`](../VALIDATION.md).

## License

GPL-3.0-only. This is a translation of Flickernoise and the Milkymist SoC,
both GPLv3. See [`NOTICE.md`](../NOTICE.md) for authors, third-party material
and the presets.
