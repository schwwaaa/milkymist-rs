# How the engine works

This explains the Milkymist frame pipeline, how this port reproduces it, and
every place it had to make an assumption. Read it before changing
`tmu.rs`, `pixel.rs`, `overlay.rs` or the shaders.

## The core idea: a feedback loop

Each frame starts from **the previous frame's image**. That image is
resampled through a slightly distorted grid (zoomed, rotated, warped),
darkened a little, and then the waveform and a few shapes are drawn on top.
The result becomes the input to the next frame.

Anything drawn once is therefore carried, stretched and faded by every later
frame. The trails, tunnels and smoke are just a waveform seen through many
iterations of a warp. Two consequences follow:

1. **Small numeric differences compound.** A rounding difference of one
   colour level in one frame is resampled into neighbours 24 times per
   second. That is why this port copies the hardware's integer arithmetic
   instead of using floats.
2. **Resolution changes the look.** Every resample blurs by a fraction of a
   texel. At 512² that blur is coarse and smoky; at 2048² it is a quarter as
   wide, so images stay crisp. Same equations, different picture.

## One frame, step by step

Timing is set by audio: 2,000 samples at 48 kHz = 1/24 s = one frame.

| # | Step | Where (original) | Where (here) |
|---|---|---|---|
| 1 | Band energies `bass/mid/treb` and smoothed `*_att` | `analyzer.c`, `sampler.c` | `mm_audio::Analyzer` |
| 2 | Reset built-ins to initial values, write audio/time | `eval.c` | `Program::eval_frame` |
| 3 | Per-frame equations, once | PFPU | `Program::eval_frame` |
| 4 | Per-vertex equations + built-in warp, 33×33 points | PFPU + `finish-pvv.fnp` | `Program::eval_mesh` |
| 5 | `decay` → integer brightness 0–63 with error diffusion | `raster.c` | `Planner::plan` |
| 6 | Warp + darken previous image into new image | TMU | `tmu.wgsl` (warp job) |
| 7 | Draw motion vectors, borders, waveform | CPU, `line.c` | `overlay.rs` → `overlay.wgsl` |
| 8 | Camera field, then images, added into the new image | TMU | `tmu.wgsl` (layer jobs) |
| 9 | Stretch to screen; video echo on top | TMU | `tmu.wgsl` (stretch, echo jobs) |

## The texture mapping unit (TMU)

One hardware block does steps 6 and 8. Given a grid of rectangles and the
**source** coordinate of every grid corner, it fills each destination pixel:

1. **Interpolate.** Within a rectangle, the corner coordinates are
   interpolated down the left and right edges, then across the row. The
   hardware does this with a stepping counter that adds `Δ/size` per pixel
   and carries the remainder (a DDA). `tmu::dda` computes the counter's value
   after `n` steps in closed form, so each GPU thread can work alone. A test
   compares it with a cycle-by-cycle model of the Verilog.

   This is **bilinear interpolation of the grid**. A GPU drawing two triangles
   per rectangle would interpolate linearly per triangle and leave a diagonal
   crease in every cell. That's why the warp is a compute shader, not a
   triangle mesh.

2. **Wrap, then clamp.** Coordinates are fixed point with 6 fractional bits
   (1/64 texel). With `bTexWrap` they are ANDed with `size·64 − 1`. Then
   anything negative becomes 0, and anything beyond `(size−1)·64` becomes
   exactly that. Side effect: the last row and column never blend with a
   neighbour (fraction forced to 0), so reads past the edge always have
   weight 0.

3. **Filter.** Four texels, weights `(64−fx)(64−fy)`, `fx(64−fy)`,
   `(64−fx)fy`, `fx·fy`. The sum is divided by 4096 with round-half-to-even.

4. **Darken.** `c' = floor(c·(b+1)/64)` per channel. At `b = 62`, every lit
   channel loses **at least one** level per frame (`floor(1·63/64) = 0`).
   With only 32 red levels, dim trails die within ~30 frames. Float
   pipelines never do this; it is a large part of the Milkymist look.

5. **Blend.** `round_half_even((src·(a+1) + dst·(63−a)) / 64)`, or
   additive `src·(a+1) + dst·64` with saturation.

`pixel.rs` and `tmu.rs` are the readable definitions; `shaders/tmu.wgsl` is
the same code for the GPU. `tests/gpu_matches_cpu.rs` keeps them identical.

## The overlay

Waves, borders and motion-vector dots were drawn by the CPU with GD's thick
Bresenham line (`line.c`) using 6-bit alpha. Thick or overlapping lines
blend the same pixel more than once, and that is visible. `overlay.rs`
records the shapes the original drew, in order; the CPU reference
rasterizes them with the original algorithms, the GPU draws the same
pixels in parallel (see "Overlay pass" below). Only wave modes 2–6 were
implemented on the Milkymist; modes 0, 1, 7 and 8 draw nothing, as on the
device.

## Camera and image layers

After the overlay, `raster.c` adds up to three pictures into the new
feedback image with the TMU in **additive** mode (`src·(a+1) + dst·64`,
saturating), alpha `64·value − 1` clamped to 63:

* **Camera** (`video_a`): one 720×288 PAL field stretched over the whole
  square image. The capture hardware converted YCbCr → RGB and then
  **truncated** to RGB565 (`bt656cap_colorspace.v`). Stand-in pictures are
  bilinearly resized to 720×288 and truncated the same way.
* **Images** (`image1_*`, `image2_*`): `image_index` picks a file from the
  patch's list; it is centred at `(image_x, image_y)·texsize`, sized
  `width·zoom × height·zoom·4/3` (the 4/3 undoes the 4:3 screen stretch).
  Files were converted with **Floyd–Steinberg** dithering
  (`pixbuf/dither.c`, ported exactly in `images.rs`); alpha was ignored.

Because these layers are added every frame, their content accumulates in
the feedback loop. A dark scene with a bright subject is what the camera
patches expect.

## PFPU arithmetic

The co-processor that ran patch equations was not IEEE-754:

| Operation | Hardware behaviour | Here |
|---|---|---|
| `+ −` | one guard digit, truncate | exact sum truncated toward zero (see Assumptions) |
| `×` | 24×24-bit product, truncate | exact product truncated toward zero |
| denormals | any zero exponent = 0 | flushed on every float op |
| `sin cos` | angle × 8192/2π, truncate to int, 2,048-entry quarter-wave ROM | identical, ROM copied verbatim |
| `a/b` | `tsign(a,b) · invsqrt(|b|)²` | identical |
| `invsqrt` | Quake magic number + 2 Newton steps | identical |
| `sqrt(x)` | `x · invsqrt(x)` | identical |
| `above`, `equal`, `if` | bitwise sign-magnitude compare / bit equality / "register ≠ 0" | identical |

`--math ieee` switches all of this off for comparison.

## Resolution scaling

`texsize` other than 512 changes only what is measured in pixels:
line thickness, dot length, the 30-pixel border cap and the 20-pixel wave
amplitude of modes 4/6, all × `texsize/512`. The grid stays 32×32 (its
cells just get bigger), and all equations are unchanged.

### HD softening (`--soften`, Render → "HD softening")

Why higher resolutions look *different*, not just sharper: every frame the
warp resamples the feedback image with bilinear filtering, which blurs it
by a fraction of **one texel**. Over the ~50 frames a trail survives, that
blur adds up. At 512² a texel is 1/512 of the screen; at 2048² it is
1/2048, so the accumulated blur is four times smaller and trails look
crisper and more contrasty than the original.

Softening adds the missing blur back. Bilinear resampling at a random
sub-texel offset blurs with variance ≈ 1/6 texel². To look like 512, a
2048² image (scale `S = 4`) needs the blur of one 512-texel, i.e. variance
`S²/6` in its own texels, of which it already gets `1/6`. The extra blur is
a Gaussian with

```text
σ² = (S² − 1) / 6   texels²
```

applied once per frame, as two passes (horizontal then vertical) with
integer weights that sum to 256 and round half-to-even, so the result stays
on the pixel grid (RGB565 or 10-bit) and GPU and CPU stay bit-identical
(`plan::soften_kernel`, `shaders/blur.wgsl`, test `hd_softening_matches`).

### Output aspect (`--aspect`, Render → "Aspect")

The feedback image is square; the original stretched it onto a 4:3 VGA
screen. Three modes:

| Mode | What happens | Use |
|---|---|---|
| `stretch` (default) | Square image fills the output, whatever its shape | Authentic on 4:3; distorted on 16:9 |
| `fit` | A 4:3 picture centred, black bars left/right | 16:9 projector, original proportions |
| `fill` | The 4:3 picture is cropped top/bottom to fill the width | 16:9, no bars, loses some top/bottom |

Only the four corners of the final screen-stretch job change; nothing else
in the pipeline knows about the output shape.

### A/B compare (Render → "A/B compare")

The app runs a second engine at 512² on the same patch and audio, and the
presenter shows its left half next to the high-resolution right half.

## Overlay pass (waveforms, borders, motion vectors)

`overlay.rs` turns the preset's waveform, borders and motion vectors into
a short list of **shapes** — lines (thick, dashed, dotted), horizontal
spans and rectangles — each with a colour, alpha and blend mode, in
drawing order (`build_overlay`). `rasterize` turns them into pixels
exactly as `line.c` did (the CPU reference).

The GPU draws the same shapes without the CPU ever listing pixels, which
matters at 4K: Slow Shift Matrix at 4096² is 3.2 million pixel writes per
frame — 6.5 ms of CPU work before 0.3.0, now 31 shapes.

1. **Closed form of Bresenham.** A line's pixel `i` steps along its long
   axis by 1 and along its short axis by `⌊(2·short·i + long) / (2·long)⌋`,
   the same pixels the step-by-step algorithm visits (checked against it
   by brute force). Dashes: pixel `i` is on if `⌊(i+1)/dash⌋` is even.
   So any pixel can ask "does shape *s* cover me?" with a few integer
   operations (`shape_covers`, `covers()` in `overlay.wgsl`).
2. **Tiles.** The CPU sorts shapes into 16×16-pixel tiles by bounding box
   (`bin_shapes`, keeping drawing order). The GPU runs one workgroup per
   tile that has shapes; each pixel walks its tile's list in order and
   blends every shape that covers it — the same order the original drew.
3. **Proof.** Test `gpu_shapes_match_the_reference_pixel_for_pixel`
   (4,000 random shapes) and all GPU-vs-CPU preset tests are bit-identical.

## Smooth mode: 60 fps (and 10-bit colour)

The original drew 24 frames per second, and every preset describes its
motion **per frame**. On a 60 Hz display 24 fps judders (frames are shown
for 3, 2, 3, 2… refreshes). Rendering the feedback loop 60 times a second
would not fix it faithfully: the waveform is stamped into the feedback
once per frame (dots would become streaks), each resample blurs a little
(2.5× the resamples = blurrier), and the hardware's rounding fade happens
per frame. So smooth mode leaves the loop alone and adds frames in between.

**The loop runs as designed, 24 times a second.** Each *tick* runs the
equations, warps, darkens, stamps the overlay and image/camera layers, and
composes the screen — `GpuEngine::render`, unchanged.

**Frames in between are views.** At a point `t` between two ticks (0 = the
last one drawn, 1 = the next), `GpuEngine::render_between` warps the
current feedback image along the *next* tick's mesh scaled by `t`, darkens
it by `decay^t` into a scratch image, and composes the screen from that
(echo, OSD). The mesh is "where each point copies from"; its offset from
the neutral grid is the motion, so `t` of the motion is
`grid + t·(mesh − grid)` (`smooth::scale_mesh`). At `t = 1` this is
*exactly* the next tick's warp — test `in_between_at_t1_is_the_next_frame`
checks it bit for bit — so motion flows into the next real frame without
a jump. Nothing is fed back, so nothing drifts or accumulates. The price
is one tick (42 ms) of latency: the next tick's warp must be known before
the frames leading up to it are shown.

**Clock.** In smooth mode the display paces the loop (vertical sync), and
ticks come from a 24 Hz clock measured in real time; audio is collected
into a 2,000-sample window that each tick analyses (the original analysed
every block from scratch, so the levels are the same). `render.fps` caps
the rate (default 60; 0 = whatever the display does).

**10-bit colour (`Depth::Deep30`).** At 4K the RGB565 steps (32 levels of
red and blue) band visibly. Smooth mode stores 10 bits per channel in the
same 32-bit words (`pixel.rs`): every TMU, blend and overlay operation is
the same formula at a different bit depth, selected by a shader constant
(`override DEEP` in `pixel.wgsl`).

The decay needed care. The hardware computes `(B·c) >> 6`, *rounding
down*: on top of the multiplication it removes `frac(B·c/64)` of a level
every frame — almost a whole level for dim pixels. That extra fade is
part of how presets look (it is what clears faint trails; Tornado's decay
of 0.995 alone would keep them ~20× longer). With 10 bits that rounding
would mostly disappear, so Deep30 adds back its **average**: for the
pixel's position between two hardware levels and the hardware's two
possible multipliers (error diffusion picks `B` or `B+1`), the expected
loss is computed in integers and subtracted, then the result is rounded
up or down at random in proportion to the remainder so it is right on
average too (`pixel::hw_floor_loss`, same code in `tmu.wgsl`, GPU = CPU
bit for bit in `deep_format_matches`). In between frames get `t` of it.

**How close is it?** `cargo run --release -p mm-live --example
smooth_check` runs every preset 4 s both ways and compares the final
pictures. Over the 63 bundled presets the median difference is 0.6/255
per channel. Of the 30 that are not nearly black at that moment, smooth
is a median 5 % brighter, 22 within −3 % to +10 %, the brightest +32 %
(Rovastar & Idiot24-7 – Balk Acid: its very dim areas keep a faint tail
that RGB565 cannot hold). Feedback is chaotic, so the pictures are never
pixel-identical; shapes, motion and colour match. It writes side-by-side
pictures and the in-between frames to `smooth-check/`.

## On-screen display (OSD)

A port of `osd.c`. The text box is a 600×82 RGB565 picture with rounded
corners (scaled with the output height). It is drawn onto the screen as a
TMU job with **chroma key** `0x001f`: texels of exactly that colour are
skipped, which is how the original cut out the box corners. Timing per
frame: alpha +4 until 40 (of 63), held for 90 frames, then −1 to 0. The font
is DejaVu Sans (the original used Bitstream Vera, which DejaVu is derived
from).

## Assumptions

Places where the sources leave behaviour unspecified, and what we chose:

1. **PFPU add/sub rounding.** Modelled as exact result truncated toward
   zero. The real adder keeps one guard digit, which can differ in the last
   bit for operands with very different exponents.
2. **PFPU `i2f` rounding** assumed to truncate; **`f2i` overflow** saturates.
3. **Texture coordinate width.** Grid corners are sign-extended to the TMU's
   coordinate width (18 bits at ≤ 2047 px, plus one bit per doubling above).
   This only matters for coordinates more than ~4 images away.
4. **C undefined behaviour.** Negative or NaN floats converted to unsigned
   (border size, wave alpha, colours) become 0. A negative motion-vector
   alpha wraps to "opaque", because that conversion goes through a signed
   `int` and is well-defined.
5. **Wave alpha factor above 2048.** The original table stops at 2048; larger
   sizes reuse the 2048 factor.
6. **Feedback starts black,** like the device.
7. **Image selection timing.** The original picked each frame's image from a
   recycled frame descriptor, so an `image_index` change showed up a few
   frames late. We apply it in the same frame.
8. **JPEG decoding** uses the pure-Rust `jpeg-decoder` crate instead of
   libjpeg; pixel values may differ by one level before dithering.
9. **Image sizes above 512** scale with `texsize/512`, like line widths.
   Images more than 8× the feedback size are skipped (the hardware's
   rectangle size registers could not express them either).

## Extending

* **New pixel rule:** write it in `pixel.rs` first with a unit test, then in
  the shader, then run `cargo test -p mm-engine --release`.
* **New TMU use (video, images):** build a `TmuJob` (see `cpu.rs` and
  `gpu.rs`); the shader is already general (offsets, alpha, additive).
* **New overlay shape:** add it to `Shape` in `overlay.rs` with its
  reference rasterization, a closed-form "covers this pixel?" in
  `shape_covers` and `overlay.wgsl`, and extend the random-shape test.
