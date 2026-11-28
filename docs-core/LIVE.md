# How the live app works

This document explains the parts around the engine: the render loop, the
inputs, and the desktop app. Read `docs/ENGINE.md` first for what happens
inside one frame.

## The pieces

```text
┌──────────────── app/src-tauri (Tauri) ────────────────┐
│ main thread: windows, menus, dialogs, UI commands      │
│   • "controls" window: HTML/JS in app/src              │
│   • "output" window: native, no webview, wgpu surface  │
└─────────┬──────────────────────────────▲───────────────┘
          │ Command (channel)            │ Observer: status, inspector,
          ▼                              │ messages (events)
┌──────── crates/mm-live: render thread ─┴──────────────┐
│ clock ◀── audio_in (cpal thread)                       │
│ inputs ◀─ midi (midir thread), osc (UDP), artnet (UDP),│
│           camera (AVFoundation queue) / video_source   │
│ patch: fnp::Program per loaded preset                  │
│ engine: mm-engine GpuEngine (+ 512² engine for A/B)    │
│ present: mm-engine Presenter → output window           │
└────────────────────────────────────────────────────────┘
```

`mm-live` has no Tauri dependency. Any other front end (a headless
appliance, a different UI) can drive it by supplying a window surface and
an `Observer`.

## Threads and why

| Thread | Owns | Why separate |
|---|---|---|
| main (Tauri) | windows, webview, dialogs | macOS requires UI work there |
| `milkymist-render` | GPU device, engines, patches, OSC/Art-Net sockets | one owner for all mutable render state: no locks in the frame path |
| `audio-input` | the cpal stream | cpal streams are not `Send` on every platform |
| midir / AVFoundation callbacks | OS-owned | they push into channels / a mutex-protected latest frame |

The render thread never blocks on the UI. UI requests arrive as
`runtime::Command` values on a channel and are applied at the start of the
next frame.

One macOS rule shaped the design: a Metal surface must be created on the
main thread. The app therefore creates the first `wgpu::Surface` in
`setup()`, hands it to the runtime, and gives it a `SurfaceFactory` that
re-creates surfaces via `run_on_main_thread` if one is lost.

## Two modes (Render → Motion)

* **Smooth** (default): the display sets the pace (60 fps, or the
  display's own rate). The preset still runs exactly 24 times a second
  ("ticks", 1/24 s of audio each); every displayed frame in between is
  drawn from the last tick toward the next one, and colour is stored with
  10 bits per channel. See ENGINE.md "Smooth mode" for why and how.
  `render.fps` caps the rate (0 = follow the display).
* **Exact**: the original — one frame per 2,000 audio samples, RGB565,
  bit-identical to the hardware's arithmetic. The clock below.

In smooth mode the audio is not the clock: `smooth_clock` collects
everything that arrived into a 2,000-sample window, measures real time
since the last displayed frame, and advances the 24 Hz tick counter by it
(at most 3 ticks after a stall, so it never races to catch up). `time` is
`tick / 24`, the same as in exact mode.

## The clock in exact mode: audio drives the frame rate

The Milkymist rendered one frame per 2,000 audio samples at 48 kHz, i.e.
24 frames per second, and its `time` variable advanced 1/24 s per frame.
We keep that:

1. `audio_in` converts whatever the device delivers (any format, rate,
   channel count) to 48 kHz stereo 16-bit and sends chunks.
2. `FrameAssembler` cuts them into 2,000-sample frames. If more than half
   a second piles up (the GPU fell behind), the backlog is dropped so the
   picture stays in sync with the sound.
3. Each frame first takes **all** audio that has arrived. If more than
   one frame's worth is waiting (a frame took longer than 1/24 s), the
   older audio is skipped and counted ("skipped" in the status line), so
   latency can never build up while the app runs.
4. Each frame waits for the next audio frame. With no audio input (or if
   audio stops for more than ~3 frame periods) a 24 Hz timer with silence
   takes over, so the visuals never freeze.

`time` is computed from the frame count (`frame / 24`) each frame rather
than accumulated, so no rounding error builds up over hours. (Flickernoise
added 1/24 to a float every frame; at 24 fps the two agree to within
float precision.)

## One live frame

(In smooth mode, steps 4–6 run once per tick — 0, 1 or 2 times per
displayed frame — and each displayed frame ends with the in-between view;
see "Two modes".)

1. Apply UI commands.
2. Poll MIDI, OSC and Art-Net (all non-blocking).
3. Take the newest camera field, or the next frame-folder image.
4. Analyse audio → bass, mid, treb and their attenuated versions.
5. Pick the patch: normally the one loaded; in **mashup** mode a different
   one each frame, round-robin. They share the same feedback image, so
   their effects blend.
6. Per-frame equations, per-vertex mesh, plan, render (`mm-engine`).
7. Present to the output window (left half from the 512² engine in A/B mode).
8. Send `dmx1`–`dmx8` over Art-Net.
9. Every 6th frame (4 Hz): status and variable values (small text data;
   nothing is read back from the GPU in the live loop).
10. Auto-switch if its interval has passed.

## Inputs

### Controls: MIDI and OSC (`global.rs`, `controls.rs`, `midi.rs`, `osc.rs`)

Every preset is controllable by MIDI and by OSC. The complete list is
`docs/CONTROLS.md`. Control reaches the picture three ways:

1. **The control list** (`global.rs`) works on every preset: 21 controls,
   each with a MIDI CC and an OSC address `/mm/<id>`. MIDI and OSC go
   through the same function (`GlobalControls::set`), so they behave
   identically. Picture controls work like this: They act on the
   preset's *output* after its equations run each frame, so a preset can't
   overwrite them: zoom, rotation and move transform the warp mesh (the
   33×33 grid of "copy from here" coordinates); trails, waveform, camera
   mix and echo adjust `decay`, `wave_a`, `video_a` and
   `video_echo_alpha`. Each is neutral until its first message. App
   controls change settings; the change is saved and shown in the UI.
   Default CCs 70–91, any channel; editable in the Control tab (type or
   **Learn**, which assigns the next CC the monitor sees).
2. **Preset parameters** (`params.rs`): all 74 built-in variables of
   whichever preset is playing, at fixed numbers: MIDI channel 16 CC *n*,
   OSC `/param/<name>`. When a preset loads, each parameter is classified
   by reading its equations: if the preset never assigns it, or only
   relative to itself (`zoom = zoom + …`), a knob changes its *starting
   value* (`Program::set_base`; the engine resets built-ins to that value
   every frame, then the equations run on top). If the preset overwrites
   it outright (`zoom = 1 + …`), a knob *overrides* the equation's result
   after the per-frame code runs. Either way the knob has a visible
   effect. Channel 16 is reserved: messages on it reach only parameters.
3. **A preset's own named controls**, below. Also reachable by OSC
   `/preset/<control>`: the value is converted to the MIDI value the
   control expects and goes through the same Flickernoise rules.
4. **Preset selection**: MIDI Program Change or OSC `/patch`.

The **monitor** in the Control tab lists every incoming MIDI and OSC
message with where it went (`fader1 → whirl`, `control: Zoom`, or why
nothing happened). If a knob
"does nothing", the monitor shows whether the message arrived at all and
whether anything listens to it.

A preset's own controls are declared in a `midi` block. Flickernoise's
rules are reproduced exactly (port of `stimuli.c`):

* A control is a (channel, controller number). Channel 0 means "any
  channel"; an exact channel match wins over channel 0.
* Each control type maps the 0–127 value differently: `fader`/`pot`
  linearly to 0–1; `differential` encoders accumulate (cyclic or
  unbounded); `button` types are momentary, toggle or range buttons.
* On patch load, each control is set from the last value seen on that
  controller (`MidiState`), so faders don't jump when you switch presets;
  differential controls restart at 0.
* A value is written to both the per-frame and per-vertex copies of the
  variable.

Program Change *n* selects playlist entry *n* (Inputs → MIDI to disable).

### OSC (`osc.rs`) — UDP port 4444

Besides `/mm/<id>` and `/preset/<control>` above:

| Address | Arguments | Effect |
|---|---|---|
| `/variable` | `i` (1–4), `f` | sets `osc1`…`osc4` |
| `/patch` | `i` | plays playlist entry *i* (0 = first) |
| `/osd` | `s` | shows text on the output |
| `/midi` | `m` | injects a MIDI message |

Test from a Mac Terminal with any OSC tool, e.g. `oscsend` from liblo
(`brew install liblo`): `oscsend localhost 4444 /patch i 5`.

### DMX over Art-Net (`artnet.rs`) — UDP port 6454

The original had a DMX input and output port. Today DMX travels over
Ethernet as **Art-Net**, which every lighting desk and USB-DMX node speaks.

* **Input:** ArtDMX packets on the chosen universe; channels you pick
  (default 1–8) become `idmx1`…`idmx8` as `value/255`.
* **Output:** each frame `dmx1`…`dmx8` (clamped to 0–1, ×255) are sent to
  the chosen address (default broadcast) starting at the chosen channel.

### Camera (`camera.rs`, `macos_camera.m`)

macOS only in this version. AVFoundation (the bridge from Junkpile
example 14) delivers 640×480 BGRA frames on its own queue. Each frame is
converted right there into a Milkymist camera field (720×288, truncated
to RGB565; see ENGINE.md), and the render thread takes the newest one. The
first use triggers the macOS camera permission prompt.

Other systems, or no camera: Inputs → Video input → "Image / frame folder".

## The app

### Windows

* **output**: native window created with `tauri::window::WindowBuilder`
  (Tauri's `unstable` feature). Closing it only hides it; "Show output"
  brings it back. "Send to display" moves it to a monitor and makes it
  fullscreen there.
* **controls**: plain HTML/CSS/JS, no bundler, no npm (`app/src`).
  `withGlobalTauri` exposes `window.__TAURI__`.

### Commands and events

Every button calls a Rust function marked `#[tauri::command]` in
`app/src-tauri/src/main.rs` (e.g. `load_preset`, `apply_settings`,
`apply_source`). The render thread reports back through three events:
`mm-status`, `mm-inspector`, `mm-message`.
The capability file `app/src-tauri/capabilities/default.json` allows the
controls window to use them.

### Files on disk (macOS)

| What | Where |
|---|---|
| Settings, last preset, extra folders | `~/Library/Application Support/org.milkymist-rs.player/config.json` |
| Your saved presets | `~/Documents/Milkymist RS Presets/` |
| Bundled presets | inside the app: `Milkymist RS.app/Contents/Resources/presets/` |

Bundled presets are read-only. Editing one and pressing Save writes a copy
into your preset folder under the name in the editor.

### Diagnostics

Start the app from Terminal with `MILKYMIST_LOG_STATUS=1` to print the
frame rate, preset and audio level once a second.

## Adding a feature: the usual path

1. Add a variant to `runtime::Command` and handle it in `Runtime::handle`.
2. Add a `#[tauri::command]` in `main.rs` that sends it, and list it in
   `generate_handler!`.
3. Call it from `app.js` with `invoke("name", { args })`.
4. If it's a setting, add a field (with a default) to `settings.rs`; old
   `config.json` files keep loading because every field has a default.

## Releasing outside your own machines

`cargo tauri build` produces an **ad-hoc signed** app: it runs on the Mac
that built it, and on others after "Open Anyway" in Privacy & Security. For
a public or commercial release:

1. Join the Apple Developer Program and create a *Developer ID Application*
   certificate.
2. Set `bundle.macOS.signingIdentity` in `tauri.conf.json` to that
   certificate's name, and provide notarization credentials
   (`APPLE_ID`, `APPLE_PASSWORD`, `APPLE_TEAM_ID` environment variables);
   `cargo tauri build` then signs and notarizes.
3. Ship the source code with every build (GPLv3), and resolve the
   trademark and preset-licensing points in `NOTICE.md`.
