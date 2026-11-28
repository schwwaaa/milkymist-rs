# Validation record

Vocabulary (from the Junkpile documentation standard):

* **Static reviewed** — files/config/syntax inspected.
* **Build verified** — build completed on a named platform.
* **Runtime tested** — central path launched and worked on a named platform.
* **Cross-platform verified** — tested on all claimed targets.

## Milestone 1 — 2026-11-18

| Platform | Level | Details |
|---|---|---|
| Linux x86_64, Rust 1.97, software Vulkan (Mesa llvmpipe 25.2, LLVM 20) | **Build verified, runtime tested** | `cargo build`, `cargo clippy -D warnings`, `cargo fmt --check`, `cargo test --workspace --release` with `MM_REQUIRE_GPU=1`: 39 tests pass. `mmrender` rendered Tornado, Digital Flame, Eight bit starfield, Balk Acid at 512² (40–60 frames/s) and Balk Acid at 2048² → 1920×1440. Frames inspected visually. |
| macOS / Apple Silicon / Metal | **Runtime tested (by the user)** | Reported working on 2026-11-18 (README steps 2–4). Exact macOS version and GPU not yet recorded. |
| Windows / DX12 | **Not tested** | |

### What the tests prove

* `fnp/tests/all_presets.rs`: all 123 presets parse, compile and run 3
  frames. Statement counts were cross-checked against a text count for
  sample presets.
* `mm-engine/src/tmu.rs`: the closed-form interpolator equals a
  cycle-by-cycle model of `tmu2_geninterp18.v` for 11 divisors × ~860 deltas
  × every step.
* `mm-engine/src/pixel.rs`: decay, rounding and alpha against hand-worked
  values from the Verilog.
* `mm-engine/tests/gpu_matches_cpu.rs`: GPU feedback **and** screen buffers
  are bit-identical to the CPU reference for every frame of 10 presets
  (20–60 frames each, 22k–340k lit pixels), at 512² and 1024².

### What is *not* proven

* That the CPU reference equals the physical Milkymist One. It is derived
  from the RTL and C sources; no hardware capture was available. See
  `docs/ENGINE.md` → *Assumptions*.
* Real-time performance on Metal.

## Milestone 1.1 — 2026-11-19: image and camera layers

| Platform | Level | Details |
|---|---|---|
| Linux x86_64, software Vulkan (llvmpipe) | **Build verified, runtime tested** | `cargo fmt --check`, `cargo clippy -D warnings`, `cargo test --workspace --release` with `MM_REQUIRE_GPU=1`: all tests pass, including new GPU-vs-CPU comparisons for Star Ballet, Sailing, Starpainter (512² and 1024²) and the camera layer (Personal Shroomery, Disc Explosion). |
| macOS / Metal | **Not tested** | |

### Comparison with real Milkymist One screenshots

53 full-size screenshots from m-labs-intl.com/misc/m1 were compared with
renders of the same presets (built-in test sound, so only style and
structure can match, not the exact moment):

* All screenshots use ≤ 32/64/32 colour levels: RGB565 confirmed.
* Image presets (Sailing, Star Ballet ×3, Starpainter) now match closely:
  same logo, text cascade, star clouds.
* Non-camera presets (Explosive Minds, Torrid Tales, Pyramids, Plasma
  Streams, Interwoven, Clouded Bottle, Airs, Eight bit starfield) match in
  structure, line style and banding.
* Camera presets match in structure when given a dark-background stand-in
  (Personal Shroomery, Eerie Beri); a final check needs a live camera.
* Colour differences in Balk Acid, Cosmic Echoes, Aqualung, Slow Shift
  Matrix are attributed to audio/time-driven colour (unverified).

## 0.2.0 — 2026-11-19: the complete app

| Platform | Level | Details |
|---|---|---|
| Linux x86_64, Rust 1.97, software Vulkan (llvmpipe), Xvfb display | **Build verified, runtime tested** | `cargo fmt --check`; `cargo clippy --workspace --all-targets -D warnings`; `cargo test --workspace` with `MM_REQUIRE_GPU=1`: 68 tests pass. App launched on a virtual display and driven with `xdotool` and real UDP packets (details below). `cargo tauri build --bundles deb` produced `Milkymist RS_0.2.0_amd64.deb` (123 presets, LICENSE, NOTICE inside); installed with `dpkg -i` and run with the repository's preset folder moved away: it found and played its bundled presets. |
| macOS camera bridge (`camera.rs` macOS module) | **Static reviewed + type-checked** | Compiled and clippy-clean on Linux with `--cfg mm_check_macos` (cannot link there). The Objective-C file is Junkpile example 14's, unchanged apart from a header. |
| macOS / Apple Silicon / Metal | **Not tested in this build** | First check is README steps 3–5. The 0.1.x engine was reported working on the user's Mac. |
| Windows | **Not tested** | |

### Runtime checks performed (Linux, debug build)

| Feature | How it was checked | Result |
|---|---|---|
| Output + control windows, live rendering | Launched; screenshots; status log | Both windows open; Tornado renders continuously (≈19 fps on the CPU-emulated GPU in a debug build; the 24 fps clock is the cap) |
| Resize | Output window resized to 720×540 | Renderer followed (`→ 720×540` in status) |
| Keyboard next/previous | `xdotool key Right` ×2 | Tornado → Making time → Airs |
| Library click, playing highlight, tags, OSD title | Screenshots | Correct |
| Saved settings at startup | `config.json` with 1024², A/B compare, 4:3 fit, softening, video file = `m_logo.png`, last preset Geiss - Eggs (camera) | All applied; logo appears through the camera layer |
| Editor apply / error | ⌘+Enter on the template; then a broken line | Template plays as "My preset"; error shown as `line 14: parse error` |
| New-preset template without audio | Rendered with `mmrender` on a silent WAV | Visible colour-cycling tunnel (an earlier template was black without sound and was replaced) |
| Inspector | Tab opened | Values update live |
| OSC `/patch 5`, `/osd "Hello from OSC"` | Real UDP packets to port 4444 | Switched to entry 5; text shown on output |
| Mashup | ⌘-click two presets, **Mashup selected** | "Making time + Tornado" playing |
| Missing audio / MIDI hardware | Container has no sound card | Warning shown, falls back to 24 Hz silent clock; app keeps running |

### Not runtime-tested (no hardware in the build environment)

Live audio capture, MIDI hardware, Art-Net on a real network (packet
encoding/decoding is unit-tested), live camera, Metal presentation,
fullscreen and send-to-display (no window manager), file dialogs,
`.app`/`.dmg` bundling and signing (the CI macOS job runs `cargo tauri
build --bundles app`).

## 0.2.1 — 2026-11-19

| Check | Result |
|---|---|
| Preview removed: no GPU readback left in `mm-live` (grep for `read_*`/`map_async`) | None |
| Frame rate, same software GPU, debug build | ≈19 fps with the preview (0.2.0) → 24 fps (the 24 fps clock) without |
| `cargo clippy -D warnings`, `cargo test --workspace` (`MM_REQUIRE_GPU=1`) | Clean; 67 tests pass (one fewer: the base64 test went with the preview) |
| Test preset `tools/max/Max test - MIDI and OSC.fnp` | Parses; all 8 MIDI bindings resolve; visible at rest (rendered on silence) |
| Live in the app: OSC `/variable 2 1.0`, `/variable 4 1.0`, and MIDI CC 102=127, CC 105=127 (injected via OSC `/midi`, same code path as a MIDI port) | Rotation, red outer border and white inner border appeared as specified |
| `milkymist-test.maxpat` | Generated; script check: every cord targets an existing inlet/outlet, every `s` has its `r`. **Not opened in Max** (no Max here) |
| Real MIDI port (IAC) | Not testable here (no CoreMIDI) |

## 0.2.2 — 2026-11-19: MIDI

| Check | Result |
|---|---|
| `cargo clippy -D warnings` (incl. examples and the macOS camera check), `cargo test --workspace` (`MM_REQUIRE_GPU=1`) | Clean; 72 tests pass |
| `docs/MIDI.md` equals `cargo run -p mm-live --example midi_list` output | Yes |
| No bundled preset uses CC 70–80 | Test `no_bundled_preset_uses_the_default_global_ccs` |
| Global controls on a preset with no MIDI block (Tornado): CC 70 zoom, 71 rotation, 76 camera mix | Output zoomed/rotated; the video input appeared; monitor showed `global: Zoom` etc. |
| `demo/raindance` own controls: ch1 CC7=100, ch3 CC7=60, CC24=3, ch9 CC1=127, CC99=5 | Monitor: `fader1 → whirl`, `fader3 → radius`, `enc1 → twist`, `joy1x → xoff`, CC 99 "not used". Map: radius 0.472 (60/127), twist 0.024 (3/127), xoff 1.000 |
| Global Next button (CC 79) | Next preset in Library order |
| `milkymist-test.maxpat` | Generated; every `ctlout` (CC, channel) is in `docs/MIDI.md`; cords valid; no overlapping boxes. **Not opened in Max** |
| MIDI messages in these tests | Injected through OSC `/midi` (same code path as a MIDI port after decoding). Real CoreMIDI/IAC: not testable here |

## 0.2.3 — 2026-11-19: MIDI and OSC on every preset

| Check | Result |
|---|---|
| clippy `-D warnings` (incl. macOS camera check), `cargo test --workspace` (`MM_REQUIRE_GPU=1`) | Clean; 75 tests pass |
| `docs/CONTROLS.md` equals generated output | Yes |
| Real UDP OSC to the running app, Tornado: `/mm/zoom 0.8`, `/mm/rotate 0.7`, `/mm/size 0.5`, `/mm/auto`, `/preset/fader1 0.5`, `/nonsense 1.0`, `/variable 1 0.5` | Zoom/rotation applied (UI shows 102 / 89); feedback size → 2048 and auto-switch on, both **saved to config.json** and reflected in the UI; monitor explained the three that did nothing |
| `/patch 121` then `/preset/fader1 0.5`, `/preset/enc1 5`, `/preset/green1` on demo/raindance | `fader1 → whirl`, `enc1 → twist`, `green1 → switch_rot` |
| Max patch | Generated from docs/CONTROLS.md; every OSC address and CC in it exists in the doc; cords valid; no overlapping boxes. **Not opened in Max** |
| Real CoreMIDI/IAC | Not testable here; MIDI tested by injection through OSC `/midi` (0.2.2) |

## 0.2.4 — 2026-11-20: preset parameters

| Check | Result |
|---|---|
| clippy `-D warnings` (incl. macOS camera check), `cargo test --workspace` (`MM_REQUIRE_GPU=1`) | Clean; 80 tests pass; docs/CONTROLS.md current |
| Parameter table covers every settable built-in exactly once (74); mode detection; both modes reach the frame; reset restores; all 123 presets analyse; no preset uses channel 16 | unit tests |
| Tornado (relative equations): OSC `/param/zoom 0.9`, MIDI ch16 CC18=0 (wave_r), CC23=127 (ob_r), CC22=30 (ob_size) | monitor: `param … (starting value)` for each; values shown live in section 4 |
| Jeremie - conduirebourre.com (`rot = 0.025*cos(3*time)`): `/param/rot 1.0`, `/param/wave_r 0` | monitor: `(overrides the preset's equation)`; output visibly spins at the fixed 0.2 |
| Max patch | Generated from docs/CONTROLS.md: 74 ch-16 `ctlout`s (CC 1–74), every `/param/` address present in the doc; cords valid; no overlaps. **Not opened in Max** |

## 0.2.5 — 2026-11-21

| Check | Result |
|---|---|
| clippy `-D warnings` (incl. macOS camera check), `cargo test --workspace` (`MM_REQUIRE_GPU=1`) | Clean; 82 tests pass |
| Parallel overlay bit-identical to the CPU reference | `heaviest_overlays_parallel_pass`: Slow Shift Matrix (48,700 touches/frame), Altars of Madness, Drunken Boat at 512; Slow Shift Matrix at 2048; plus all earlier GPU-vs-CPU tests |
| Audio backlog cannot build up | `backlog_never_builds_up`: 10 queued frames → newest rendered, 9 counted as skipped |
| Status line shows `work` and `skipped` | Seen in the running app |
| Real-GPU performance | **Not measurable here** (software GPU). Run the `bench` example on the Mac (README §6 E) |
| Max patch | 208+ sliders; cords valid; no overlapping visible boxes. **Not opened in Max** |

## 0.3.0 — 2026-11-25: smooth mode, 10-bit colour, shape overlay

| Check | Result |
|---|---|
| clippy `-D warnings` (incl. macOS camera check), `cargo test --workspace --release` (`MM_REQUIRE_GPU=1`) | Clean; 90 tests pass |
| Exact mode unchanged | All earlier GPU-vs-CPU preset tests still bit-identical with the new shape overlay (incl. `heaviest_overlays_parallel_pass` at 512 and 2048) |
| Shape overlay = original line drawing | `gpu_shapes_match_the_reference_pixel_for_pixel`: 4,000 random lines/spans/rectangles (thick, dashed, dotted, alpha, additive) |
| 10-bit pipeline GPU = CPU | `deep_format_matches`: Tornado, Slow Shift Matrix, Eight bit starfield, Shift, Star Ballet, Pulsating photography with camera, Tornado 1024 with softening + OSD + 4:3 fit, including the hardware-rounding fade |
| In-between frames continuous | `in_between_at_t1_is_the_next_frame`: at t = 1 the in-between screen equals the next real frame bit for bit (Tornado, Slow Shift Matrix) |
| Smooth looks like the original | `smooth_check`, 4 s per preset, 63 presets: median difference 0.6/255 per channel; of 30 presets not nearly black at that moment, median +5 % brightness, worst +32 % (Balk Acid). Pictures inspected for Tornado, Altars of Madness, Eight bit starfield, Slow Shift Matrix, Balk Acid |
| App runs in both modes | Linux, software GPU, 512: status lines `exact · 22.6 fps` and `smooth · …` (the software GPU is far too slow for 60 fps; the loop stays correct, ticks keep real time) |
| Real-GPU performance at 4K | **Not measurable here** (software GPU: ~0.5 s per 4096² frame). Run `bench -- 4096 120` on the Mac (docs/GUIDE.md §6 E) |
