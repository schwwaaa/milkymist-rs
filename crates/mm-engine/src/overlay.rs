//! Software-drawn elements: motion vectors, borders and the waveform.
//!
//! On the Milkymist these were drawn by the CPU straight into the feedback
//! image after the TMU warp (`software_draw` in `raster.c`), using a thick
//! Bresenham line routine borrowed from GD (`line.c`) and waveform code from
//! projectM 1.2 (`wave.c`).
//!
//! Here the frame's overlay is first recorded as an ordered list of drawing
//! commands ([`DrawCmd`]: thick lines and horizontal runs with their style).
//! Two consumers replay it:
//!
//! * [`rasterize`] — the reference: the original GD line routine, unchanged,
//!   producing an ordered list of pixel writes ([`Touch`]es).
//! * [`gpu_shapes`] + [`bin_shapes`] — the GPU path: each command becomes a
//!   compact shape, sorted into 16×16-pixel tiles, and `overlay.wgsl` lets
//!   every pixel walk its tile's shapes in drawing order. A thick Bresenham
//!   line touches a pixel at most once (one perpendicular run per step along
//!   its long axis), and whether it does is computable from the pixel's
//!   coordinates, so the GPU result is identical to the reference — without
//!   generating millions of writes at 4K.
//!
//! `texsize` other than 512 scales pixel-sized quantities by
//! `S = texsize / 512` (line thickness, dot length, border cap, the
//! 20-pixel amplitude of wave modes 4 and 6). At 512 the output is the
//! original's.

use crate::pixel::Depth;
use fnp::{FrameValues, Pfv};
use mm_audio::AudioFrame;

/// One pixel write: `[index, colour, mode]` where `mode = alpha(0..=64) |
/// additive << 8` and the colour is packed in the engine's [`Depth`].
pub type Touch = [u32; 3];

/// How a command is drawn.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Style {
    /// Linear 0–1 colour (converted to the pixel format when drawn).
    pub color: [f32; 3],
    /// `unsigned int` in C; ≥ 64 means opaque.
    pub alpha: u32,
    pub additive: bool,
    pub thickness: i32,
    /// 0 = solid; otherwise on/off every `dash` steps.
    pub dash: u32,
}

/// What a command draws (arguments as passed to `line.c`).
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Shape {
    /// `line(x1, y1, x2, y2)`: clipped, then thick (or dashed) Bresenham.
    Line { x1: i32, y1: i32, x2: i32, y2: i32 },
    /// `hline(y, x1, x2)` with the style's thickness.
    HLine { y: i32, x1: i32, x2: i32 },
    /// `hline(y, x0, x1)` for every `y` in `y0..=y1` with thickness 1 (a
    /// filled rectangle, as the border code draws it).
    Rect { x0: i32, y0: i32, x1: i32, y1: i32 },
}

/// One recorded drawing command.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct DrawCmd {
    pub shape: Shape,
    pub style: Style,
}

/// Records commands with a current style (mirrors `LineContext`'s API).
struct Recorder<'a> {
    out: &'a mut Vec<DrawCmd>,
    style: Style,
}

impl<'a> Recorder<'a> {
    fn new(out: &'a mut Vec<DrawCmd>) -> Self {
        Recorder {
            out,
            style: Style {
                color: [1.0; 3],
                alpha: 64,
                additive: false,
                thickness: 1,
                dash: 0,
            },
        }
    }
    fn line(&mut self, x1: i32, y1: i32, x2: i32, y2: i32) {
        self.out.push(DrawCmd {
            shape: Shape::Line { x1, y1, x2, y2 },
            style: self.style,
        });
    }
    fn hline(&mut self, y: i32, x1: i32, x2: i32) {
        self.out.push(DrawCmd {
            shape: Shape::HLine { y, x1, x2 },
            style: self.style,
        });
    }
    fn rect(&mut self, x0: i32, y0: i32, x1: i32, y1: i32) {
        self.out.push(DrawCmd {
            shape: Shape::Rect { x0, y0, x1, y1 },
            style: self.style,
        });
    }
}

/// Collects pixel touches for one frame (the reference rasteriser).
struct LineContext<'a> {
    out: &'a mut Vec<Touch>,
    hres: i32,
    vres: i32,
    dash_size: u32,
    thickness: i32,
    additive: bool,
    /// `unsigned int` in C; ≥ 64 means opaque.
    alpha: u32,
    color: u32,
}

impl<'a> LineContext<'a> {
    fn new(out: &'a mut Vec<Touch>, size: u32) -> Self {
        LineContext {
            out,
            hres: size as i32,
            vres: size as i32,
            dash_size: 0,
            thickness: 1,
            additive: false,
            alpha: 64,
            color: 0xffff,
        }
    }

    fn set_style(&mut self, st: &Style, depth: Depth) {
        self.color = depth.from_float(st.color[0], st.color[1], st.color[2]);
        self.alpha = st.alpha;
        self.additive = st.additive;
        self.thickness = st.thickness;
        self.dash_size = st.dash;
    }

    fn setpixel(&mut self, x: i32, y: i32) {
        // C compares as unsigned, so negatives are rejected too.
        if (x as u32) >= self.hres as u32 || (y as u32) >= self.vres as u32 {
            return;
        }
        let mode = self.alpha.min(64) | ((self.additive as u32) << 8);
        self.out
            .push([(y * self.hres + x) as u32, self.color, mode]);
    }

    fn hline(&mut self, y: i32, mut x1: i32, mut x2: i32) {
        let ymin = (y - (self.thickness >> 1)).max(0);
        let ymax = (y - (self.thickness >> 1) + self.thickness - 1).min(self.vres - 1);
        if x2 < x1 {
            std::mem::swap(&mut x1, &mut x2);
        }
        for yy in ymin..=ymax {
            for x in x1..=x2 {
                self.setpixel(x, yy);
            }
        }
    }

    fn vline(&mut self, x: i32, mut y1: i32, mut y2: i32) {
        let xmin = (x - (self.thickness >> 1)).max(0);
        let xmax = (x - (self.thickness >> 1) + self.thickness - 1).min(self.hres - 1);
        if y2 < y1 {
            std::mem::swap(&mut y1, &mut y2);
        }
        for xx in xmin..=xmax {
            for y in y1..=y2 {
                self.setpixel(xx, y);
            }
        }
    }

    /// `line()`: clip, then plain or dashed thick Bresenham.
    fn line(&mut self, mut x1: i32, mut y1: i32, mut x2: i32, mut y2: i32) {
        if !clip_1d(&mut x1, &mut y1, &mut x2, &mut y2, 0, self.hres) {
            return;
        }
        if !clip_1d(&mut y1, &mut x1, &mut y2, &mut x2, 0, self.vres) {
            return;
        }
        if self.dash_size != 0 {
            self.line_dashed(x1, y1, x2, y2);
        } else {
            self.line_plain(x1, y1, x2, y2);
        }
    }

    fn line_plain(&mut self, x1: i32, y1: i32, x2: i32, y2: i32) {
        let thick = self.thickness;
        let dx = (x2 - x1).abs();
        let dy = (y2 - y1).abs();
        if dx == 0 {
            self.vline(x1, y1, y2);
            return;
        } else if dy == 0 {
            self.hline(y1, x1, x2);
            return;
        }
        if dy <= dx {
            let ac = (dy as f32).atan2(dx as f32).cos();
            let mut wid = if ac != 0.0 {
                (thick as f32 / ac) as i32
            } else {
                1
            };
            if wid == 0 {
                wid = 1;
            }
            let mut d = 2 * dy - dx;
            let incr1 = 2 * dy;
            let incr2 = 2 * (dy - dx);
            let (mut x, mut y, ydirflag, xend) = if x1 > x2 {
                (x2, y2, -1, x1)
            } else {
                (x1, y1, 1, x2)
            };
            let stroke = |s: &mut Self, x: i32, y: i32| {
                let ws = y - (wid >> 1);
                for w in ws..ws + wid {
                    s.setpixel(x, w);
                }
            };
            stroke(self, x, y);
            let step = if (y2 - y1) * ydirflag > 0 { 1 } else { -1 };
            while x < xend {
                x += 1;
                if d < 0 {
                    d += incr1;
                } else {
                    y += step;
                    d += incr2;
                }
                stroke(self, x, y);
            }
        } else {
            let as_ = (dy as f32).atan2(dx as f32).sin();
            let mut wid = if as_ != 0.0 {
                (thick as f32 / as_) as i32
            } else {
                1
            };
            if wid == 0 {
                wid = 1;
            }
            let mut d = 2 * dx - dy;
            let incr1 = 2 * dx;
            let incr2 = 2 * (dx - dy);
            let (mut y, mut x, yend, xdirflag) = if y1 > y2 {
                (y2, x2, y1, -1)
            } else {
                (y1, x1, y2, 1)
            };
            let stroke = |s: &mut Self, x: i32, y: i32| {
                let ws = x - (wid >> 1);
                for w in ws..ws + wid {
                    s.setpixel(w, y);
                }
            };
            stroke(self, x, y);
            let step = if (x2 - x1) * xdirflag > 0 { 1 } else { -1 };
            while y < yend {
                y += 1;
                if d < 0 {
                    d += incr1;
                } else {
                    x += step;
                    d += incr2;
                }
                stroke(self, x, y);
            }
        }
    }

    fn dashed_set(&mut self, x: i32, y: i32, on: &mut bool, step: &mut u32, wid: i32, vert: bool) {
        *step += 1;
        if *step == self.dash_size {
            *step = 0;
            *on = !*on;
        }
        if *on {
            if vert {
                let ws = y - (wid >> 1);
                for w in ws..ws + wid {
                    self.setpixel(x, w);
                }
            } else {
                let ws = x - (wid >> 1);
                for w in ws..ws + wid {
                    self.setpixel(w, y);
                }
            }
        }
    }

    fn line_dashed(&mut self, x1: i32, y1: i32, x2: i32, y2: i32) {
        let thick = self.thickness;
        let mut step = 0u32;
        let mut on = true;
        let dx = (x2 - x1).abs();
        let dy = (y2 - y1).abs();
        if dy <= dx {
            let a = (dy as f32).atan2(dx as f32).cos();
            let wid = if a != 0.0 {
                (thick as f32 / a) as i32
            } else {
                1
            };
            let mut d = 2 * dy - dx;
            let incr1 = 2 * dy;
            let incr2 = 2 * (dy - dx);
            let (mut x, mut y, ydirflag, xend) = if x1 > x2 {
                (x2, y2, -1, x1)
            } else {
                (x1, y1, 1, x2)
            };
            self.dashed_set(x, y, &mut on, &mut step, wid, true);
            let dir = if (y2 - y1) * ydirflag > 0 { 1 } else { -1 };
            while x < xend {
                x += 1;
                if d < 0 {
                    d += incr1;
                } else {
                    y += dir;
                    d += incr2;
                }
                self.dashed_set(x, y, &mut on, &mut step, wid, true);
            }
        } else {
            let a = (dy as f32).atan2(dx as f32).sin();
            let wid = if a != 0.0 {
                (thick as f32 / a) as i32
            } else {
                1
            };
            let mut d = 2 * dx - dy;
            let incr1 = 2 * dx;
            let incr2 = 2 * (dx - dy);
            let (mut y, mut x, yend, xdirflag) = if y1 > y2 {
                (y2, x2, y1, -1)
            } else {
                (y1, x1, y2, 1)
            };
            self.dashed_set(x, y, &mut on, &mut step, wid, false);
            let dir = if (x2 - x1) * xdirflag > 0 { 1 } else { -1 };
            while y < yend {
                y += 1;
                if d < 0 {
                    d += incr1;
                } else {
                    x += dir;
                    d += incr2;
                }
                self.dashed_set(x, y, &mut on, &mut step, wid, false);
            }
        }
    }
}

/// `clip_1d` from GD. Note the window is `[mindim, maxdim]` inclusive with
/// `maxdim = hres` (one past the last pixel), as in the original.
fn clip_1d(
    x0: &mut i32,
    y0: &mut i32,
    x1: &mut i32,
    y1: &mut i32,
    mindim: i32,
    maxdim: i32,
) -> bool {
    let slope = |x0: i32, y0: i32, x1: i32, y1: i32| (y1 - y0) as f32 / (x1 - x0) as f32;
    if *x0 < mindim {
        if *x1 < mindim {
            return false;
        }
        let m = slope(*x0, *y0, *x1, *y1);
        *y0 = (*y0 as f32 - m * (*x0 - mindim) as f32) as i32;
        *x0 = mindim;
        if *x1 > maxdim {
            *y1 = (*y1 as f32 + m * (maxdim - *x1) as f32) as i32;
            *x1 = maxdim;
        }
        return true;
    }
    if *x0 > maxdim {
        if *x1 > maxdim {
            return false;
        }
        let m = slope(*x0, *y0, *x1, *y1);
        *y0 = (*y0 as f32 + m * (maxdim - *x0) as f32) as i32;
        *x0 = maxdim;
        if *x1 < mindim {
            *y1 = (*y1 as f32 - m * (*x1 - mindim) as f32) as i32;
            *x1 = mindim;
        }
        return true;
    }
    if *x1 > maxdim {
        let m = slope(*x0, *y0, *x1, *y1);
        *y1 = (*y1 as f32 + m * (maxdim - *x1) as f32) as i32;
        *x1 = maxdim;
        return true;
    }
    if *x1 < mindim {
        let m = slope(*x0, *y0, *x1, *y1);
        *y1 = (*y1 as f32 - m * (*x1 - mindim) as f32) as i32;
        *x1 = mindim;
        return true;
    }
    true
}

/// C `(unsigned int)` conversion of a float; negative/NaN (undefined in C)
/// become 0.
fn to_unsigned(v: f64) -> u32 {
    if v.is_nan() || v <= 0.0 {
        0
    } else {
        v.min(u32::MAX as f64) as u32
    }
}

/// Record the overlay commands for one frame (`software_draw`).
pub fn build_overlay(
    values: &FrameValues,
    audio: &AudioFrame,
    texsize: u32,
    out: &mut Vec<DrawCmd>,
) {
    out.clear();
    let scale = (texsize / 512).max(1) as i32;
    draw_motion_vectors(values, texsize, scale, out);
    draw_borders(values, texsize, scale, out);
    draw_wave(values, audio, texsize, scale, out);
}

/// The reference: replay commands through the original line routine,
/// producing the ordered pixel writes.
pub fn rasterize(cmds: &[DrawCmd], texsize: u32, depth: Depth, out: &mut Vec<Touch>) {
    out.clear();
    let mut ctx = LineContext::new(out, texsize);
    for c in cmds {
        ctx.set_style(&c.style, depth);
        match c.shape {
            Shape::Line { x1, y1, x2, y2 } => ctx.line(x1, y1, x2, y2),
            Shape::HLine { y, x1, x2 } => ctx.hline(y, x1, x2),
            Shape::Rect { x0, y0, x1, y1 } => {
                ctx.thickness = 1;
                for y in y0..=y1 {
                    ctx.hline(y, x0, x1);
                }
            }
        }
    }
}

// ----- GPU path ------------------------------------------------------------

/// A command as the GPU draws it: `[kind, a, b, c, d, e, colour, mode]`.
///
/// * kind 0, rectangle: `a..=c` × `b..=d` (clamped to the image).
/// * kind 1, line along x / kind 2, along y: start `(a, b)` (as i32), `c`
///   steps along the long axis, `d` total offset along the short axis,
///   `e = wid | negative<<16 | dash<<17`. After `i` steps the short-axis
///   offset is `floor((2·d·i + c) / (2·c))` — Bresenham in closed form
///   (checked against the stepping loop for every line shape up to 300 px).
///   Each step draws a run of `wid` pixels across the line, centred.
/// * `mode = alpha (0–64) | additive << 8`.
pub type GpuShape = [u32; 8];

/// Tile edge in pixels for binning.
pub const TILE: u32 = 16;

fn rect_shape(
    x0: i32,
    y0: i32,
    x1: i32,
    y1: i32,
    res: i32,
    color: u32,
    mode: u32,
) -> Option<GpuShape> {
    let (x0, x1) = (x0.min(x1).max(0), x0.max(x1).min(res - 1));
    let (y0, y1) = (y0.min(y1).max(0), y0.max(y1).min(res - 1));
    (x0 <= x1 && y0 <= y1).then_some([
        0, x0 as u32, y0 as u32, x1 as u32, y1 as u32, 0, color, mode,
    ])
}

/// Convert commands to GPU shapes (clipping and line set-up exactly as the
/// reference does them).
pub fn gpu_shapes(cmds: &[DrawCmd], texsize: u32, depth: Depth, out: &mut Vec<GpuShape>) {
    out.clear();
    let res = texsize as i32;
    for c in cmds {
        let st = &c.style;
        let color = depth.from_float(st.color[0], st.color[1], st.color[2]);
        let mode = st.alpha.min(64) | ((st.additive as u32) << 8);
        let t = st.thickness;
        match c.shape {
            // Rows y0..=y1: nothing if y0 > y1 (x may be either way round,
            // hline swaps it).
            Shape::Rect { x0, y0, x1, y1 } if y0 <= y1 => {
                out.extend(rect_shape(x0, y0, x1, y1, res, color, mode));
            }
            Shape::Rect { .. } => {}
            Shape::HLine { y, x1, x2 } => {
                let y0 = y - (t >> 1);
                out.extend(rect_shape(x1, y0, x2, y0 + t - 1, res, color, mode));
            }
            Shape::Line {
                mut x1,
                mut y1,
                mut x2,
                mut y2,
            } => {
                if !clip_1d(&mut x1, &mut y1, &mut x2, &mut y2, 0, res) {
                    continue;
                }
                if !clip_1d(&mut y1, &mut x1, &mut y2, &mut x2, 0, res) {
                    continue;
                }
                let dx = (x2 - x1).abs();
                let dy = (y2 - y1).abs();
                let dashed = st.dash != 0;
                if !dashed && dx == 0 {
                    // vline
                    let x0 = x1 - (t >> 1);
                    out.extend(rect_shape(x0, y1, x0 + t - 1, y2, res, color, mode));
                    continue;
                }
                if !dashed && dy == 0 {
                    let y0 = y1 - (t >> 1);
                    out.extend(rect_shape(x1, y0, x2, y0 + t - 1, res, color, mode));
                    continue;
                }
                let x_major = dy <= dx;
                let a = if x_major {
                    (dy as f32).atan2(dx as f32).cos()
                } else {
                    (dy as f32).atan2(dx as f32).sin()
                };
                let mut wid = if a != 0.0 { (t as f32 / a) as i32 } else { 1 };
                if !dashed && wid == 0 {
                    wid = 1;
                }
                if wid <= 0 {
                    continue;
                }
                let (sx, sy, len, minor, neg) = if x_major {
                    let (x, y, flag) = if x1 > x2 { (x2, y2, -1) } else { (x1, y1, 1) };
                    (x, y, dx, dy, (y2 - y1) * flag <= 0)
                } else {
                    let (y, x, flag) = if y1 > y2 { (y2, x2, -1) } else { (y1, x1, 1) };
                    (x, y, dy, dx, (x2 - x1) * flag <= 0)
                };
                let e = (wid as u32 & 0xffff) | ((neg as u32) << 16) | (st.dash.min(0x7fff) << 17);
                let kind = if x_major { 1 } else { 2 };
                out.push([
                    kind,
                    sx as u32,
                    sy as u32,
                    len as u32,
                    minor as u32,
                    e,
                    color,
                    mode,
                ]);
            }
        }
    }
}

/// Does `shape` cover pixel `(px, py)`? (CPU copy of the shader's test.)
pub fn shape_covers(s: &GpuShape, px: i32, py: i32) -> bool {
    match s[0] {
        0 => px >= s[1] as i32 && px <= s[3] as i32 && py >= s[2] as i32 && py <= s[4] as i32,
        kind => {
            let (major, minor_c) = if kind == 1 { (px, py) } else { (py, px) };
            let (sa, sb) = if kind == 1 {
                (s[1] as i32, s[2] as i32)
            } else {
                (s[2] as i32, s[1] as i32)
            };
            let len = s[3] as i32;
            let i = major - sa;
            if i < 0 || i > len {
                return false;
            }
            let dash = (s[5] >> 17) as i32;
            if dash != 0 && ((i + 1) / dash) % 2 != 0 {
                return false;
            }
            let n = if len == 0 {
                0
            } else {
                (2 * s[4] as i32 * i + len) / (2 * len)
            };
            let neg = (s[5] >> 16) & 1 != 0;
            let center = if neg { sb - n } else { sb + n };
            let wid = (s[5] & 0xffff) as i32;
            let ws = center - (wid >> 1);
            minor_c >= ws && minor_c < ws + wid
        }
    }
}

/// Tiles each shape may touch, in drawing order: `offsets[t]..offsets[t+1]`
/// indexes `items` (shape indices) for tile `t`; `active` lists the tiles
/// with at least one shape.
#[derive(Default)]
pub struct Bins {
    pub tiles_x: u32,
    pub offsets: Vec<u32>,
    pub items: Vec<u32>,
    pub active: Vec<u32>,
    pairs: Vec<(u32, u32)>,
}

/// Sort shapes into tiles (stable: drawing order is kept within a tile).
pub fn bin_shapes(shapes: &[GpuShape], texsize: u32, bins: &mut Bins) {
    let tiles_x = texsize.div_ceil(TILE);
    let ntiles = (tiles_x * tiles_x) as usize;
    bins.tiles_x = tiles_x;
    bins.pairs.clear();
    let res = texsize as i32;
    let tile = TILE as i32;
    let push_rect = |pairs: &mut Vec<(u32, u32)>, i: u32, x0: i32, y0: i32, x1: i32, y1: i32| {
        let (x0, x1) = (x0.max(0), x1.min(res - 1));
        let (y0, y1) = (y0.max(0), y1.min(res - 1));
        if x0 > x1 || y0 > y1 {
            return;
        }
        for ty in y0 / tile..=y1 / tile {
            for tx in x0 / tile..=x1 / tile {
                pairs.push((ty as u32 * tiles_x + tx as u32, i));
            }
        }
    };
    for (i, s) in shapes.iter().enumerate() {
        let i = i as u32;
        match s[0] {
            0 => push_rect(
                &mut bins.pairs,
                i,
                s[1] as i32,
                s[2] as i32,
                s[3] as i32,
                s[4] as i32,
            ),
            kind => {
                let (sa, sb) = if kind == 1 {
                    (s[1] as i32, s[2] as i32)
                } else {
                    (s[2] as i32, s[1] as i32)
                };
                let len = s[3] as i32;
                let minor = s[4] as i32;
                let neg = (s[5] >> 16) & 1 != 0;
                let wid = (s[5] & 0xffff) as i32;
                let at = |i: i32| {
                    let n = if len == 0 {
                        0
                    } else {
                        (2 * minor * i + len) / (2 * len)
                    };
                    if neg {
                        sb - n
                    } else {
                        sb + n
                    }
                };
                // Walk the long axis one tile at a time.
                let mut m0 = sa.max(0);
                let m_end = (sa + len).min(res - 1);
                while m0 <= m_end {
                    let m1 = ((m0 / tile) * tile + tile - 1).min(m_end);
                    let (c0, c1) = (at(m0 - sa), at(m1 - sa));
                    let lo = c0.min(c1) - (wid >> 1);
                    let hi = c0.max(c1) - (wid >> 1) + wid - 1;
                    if kind == 1 {
                        push_rect(&mut bins.pairs, i, m0, lo, m1, hi);
                    } else {
                        push_rect(&mut bins.pairs, i, lo, m0, hi, m1);
                    }
                    m0 = m1 + 1;
                }
            }
        }
    }
    // Stable counting sort by tile.
    bins.offsets.clear();
    bins.offsets.resize(ntiles + 1, 0);
    for &(t, _) in &bins.pairs {
        bins.offsets[t as usize + 1] += 1;
    }
    bins.active.clear();
    for t in 0..ntiles {
        if bins.offsets[t + 1] != 0 {
            bins.active.push(t as u32);
        }
        bins.offsets[t + 1] += bins.offsets[t];
    }
    bins.items.clear();
    bins.items.resize(bins.pairs.len(), 0);
    let mut fill: Vec<u32> = bins.offsets[..ntiles].to_vec();
    for &(t, i) in &bins.pairs {
        bins.items[fill[t as usize] as usize] = i;
        fill[t as usize] += 1;
    }
}

fn draw_motion_vectors(v: &FrameValues, texsize: u32, scale: i32, out: &mut Vec<DrawCmd>) {
    let alpha = (64.0 * v.get(Pfv::MvA) as f64) as i32;
    if alpha == 0 {
        return;
    }
    let (mv_x, mv_y) = (v.get(Pfv::MvX), v.get(Pfv::MvY));
    if mv_x == 0.0 || mv_y == 0.0 {
        return;
    }
    let mut ctx = Recorder::new(out);
    ctx.style.color = [v.get(Pfv::MvR), v.get(Pfv::MvG), v.get(Pfv::MvB)];
    ctx.style.alpha = alpha as u32; // a negative int wraps to "opaque", as in C
    let mut l = v.get(Pfv::MvL) as i32;
    l = l.clamp(1, 10) * scale;
    ctx.style.thickness = l;

    let ts = texsize as f32;
    let offsetx = v.get(Pfv::MvDx) * ts;
    let intervalx = ts / mv_x;
    let offsety = v.get(Pfv::MvDy) * ts;
    let intervaly = ts / mv_y;
    let nx = (mv_x as f64 + 1.5) as i32;
    let ny = (mv_y as f64 + 1.5) as i32;
    for y in 0..ny {
        for x in 0..nx {
            let px = ((offsetx + x as f32 * intervalx) as i32).clamp(0, texsize as i32 - 1);
            let py = ((offsety + y as f32 * intervaly) as i32).clamp(0, texsize as i32 - 1);
            let half = l >> 1;
            ctx.hline(py, px - half, px + half);
        }
    }
}

fn draw_borders(v: &FrameValues, texsize: u32, scale: i32, out: &mut Vec<DrawCmd>) {
    let cap = 30 * scale as u32;
    let of = to_unsigned(texsize as f64 * v.get(Pfv::ObSize) as f64 * 0.5).min(cap) as i32;
    let iff = to_unsigned(texsize as f64 * v.get(Pfv::IbSize) as f64 * 0.5).min(cap) as i32;
    let texof = texsize as i32 - of;
    let cmax = texsize as i32 - 1;
    let rect = |out: &mut Vec<DrawCmd>,
                x0: i32,
                y0: i32,
                x1: i32,
                y1: i32,
                color: [f32; 3],
                alpha: u32| {
        let mut ctx = Recorder::new(out);
        ctx.style.color = color;
        ctx.style.alpha = alpha;
        if y0 <= y1 {
            ctx.rect(x0, y0, x1, y1);
        }
    };

    let ob_alpha = to_unsigned(80.0 * v.get(Pfv::ObA) as f64);
    if of != 0 && ob_alpha != 0 {
        let c = [v.get(Pfv::ObR), v.get(Pfv::ObG), v.get(Pfv::ObB)];
        rect(out, 0, 0, of, cmax, c, ob_alpha);
        rect(out, of, 0, texof, of, c, ob_alpha);
        rect(out, texof, 0, cmax, cmax, c, ob_alpha);
        rect(out, of, texof, texof, cmax, c, ob_alpha);
    }
    let ib_alpha = to_unsigned(80.0 * v.get(Pfv::IbA) as f64);
    if iff != 0 && ib_alpha != 0 {
        let c = [v.get(Pfv::IbR), v.get(Pfv::IbG), v.get(Pfv::IbB)];
        rect(out, of, of, of + iff - 1, texof - 1, c, ib_alpha);
        rect(
            out,
            of + iff,
            of,
            texof - iff - 1,
            of + iff - 1,
            c,
            ib_alpha,
        );
        rect(out, texof - iff, of, texof - 1, texof - 1, c, ib_alpha);
        rect(
            out,
            of + iff,
            texof - iff,
            texof - iff - 1,
            texof - 1,
            c,
            ib_alpha,
        );
    }
}

/// Wave vertices for the implemented modes (`compute_wave_vertices`).
/// Modes 0, 1, 7, 8 were never implemented on the Milkymist and draw nothing.
fn wave_vertices(v: &FrameValues, audio: &AudioFrame, texsize: u32, scale: i32) -> Vec<(i32, i32)> {
    let s = |i: usize| audio.samples.get(i).copied().unwrap_or(0) as f64 / 32768.0;
    let ts = texsize as f64;
    let ws = v.get(Pfv::WaveScale) as f64;
    let wave_x = v.get(Pfv::WaveX) as f64;
    let wave_y = 1.0 - v.get(Pfv::WaveY) as f64; // flipped in eval.c
    let amp = 20.0 * scale as f64;
    match v.get(Pfv::WaveMode) as i32 {
        2 | 3 => (0..32)
            .map(|i| {
                let (s1, s2) = (s(8 * i) as f32 as f64, s(8 * i + 32 + 1) as f32 as f64);
                (
                    ((s1 * ws * 0.5 + wave_x) * ts) as i32,
                    ((s2 * ws * 0.5 + wave_y) * ts) as i32,
                )
            })
            .collect(),
        4 => {
            let step = (4.0 * ts / 505.0) as f32 as f64;
            (1..=64)
                .map(|i| {
                    let (s1, s2) = (s(8 * i) as f32 as f64, s(8 * i - 2) as f32 as f64);
                    let dy_adj = (s1 * amp * ws - s2 * amp * ws) as f32 as f64;
                    let y = (s1 * amp * ws + ts * wave_x) as i32;
                    let x = (i as f64 * step + dy_adj) as i32;
                    (x, y)
                })
                .collect()
        }
        5 => {
            let t = v.get(Pfv::Time);
            let (cos_r, sin_r) = ((t * 0.3).cos() as f64, (t * 0.3).sin() as f64);
            (0..32)
                .map(|i| {
                    let (s1, s2) = (s(8 * i) as f32 as f64, s(8 * i + 64 + 1) as f32 as f64);
                    let x0 = (2.0 * s1 * s2) as f32 as f64;
                    let y0 = (s1 * s1 - s2 * s2) as f32 as f64;
                    (
                        (ts * ((x0 * cos_r - y0 * sin_r) * ws * 0.5 + wave_x)) as i32,
                        (ts * ((x0 * sin_r + y0 * cos_r) * ws * 0.5 + wave_y)) as i32,
                    )
                })
                .collect()
        }
        6 => {
            let inc = ts / 64.0;
            let offset = ts * (1.0 - wave_x);
            (0..64)
                .map(|i| {
                    let sm = s(8 * i) as f32 as f64;
                    ((i as f64 * inc) as i32, (sm * amp * ws + offset) as i32)
                })
                .collect()
        }
        _ => Vec::new(),
    }
}

fn draw_wave(
    v: &FrameValues,
    audio: &AudioFrame,
    texsize: u32,
    scale: i32,
    out: &mut Vec<DrawCmd>,
) {
    let verts = wave_vertices(v, audio, texsize, scale);
    if verts.is_empty() {
        return;
    }
    let mode = v.get(Pfv::WaveMode) as u32;
    let mut wave_o = v.get(Pfv::WaveA);
    let size_factor = |t: [f32; 4]| match texsize {
        256 => t[0],
        512 => t[1],
        1024 => t[2],
        _ => t[3], // 2048 and up (the original had no entry above 2048)
    };
    if mode == 2 || mode == 5 {
        wave_o *= size_factor([0.07, 0.09, 0.11, 0.13]);
    } else if mode == 3 {
        wave_o *= size_factor([0.075, 0.15, 0.22, 0.33]);
        wave_o *= 1.3;
        let treb = v.get(Pfv::Treb);
        wave_o *= treb * treb;
    }
    let (mut r, mut g, mut b) = (v.get(Pfv::WaveR), v.get(Pfv::WaveG), v.get(Pfv::WaveB));
    if v.get(Pfv::WaveBrighten) as i32 != 0 {
        if r > g && r > b {
            b /= r;
            g /= r;
            r = 1.0;
        } else if b > g && b > r {
            r /= b;
            g /= b;
            b = 1.0;
        } else {
            b /= g;
            r /= g;
            g = 1.0;
        }
    }
    let mut ctx = Recorder::new(out);
    ctx.style.color = [r, g, b];
    ctx.style.alpha = to_unsigned(100.0 * wave_o as f64); // "boost" hack from wave.c
    if v.get(Pfv::WaveUsedots) as i32 != 0 {
        ctx.style.dash = 2;
    }
    let thick = v.get(Pfv::WaveThick) as i32 != 0;
    ctx.style.thickness = match (thick, texsize <= 512) {
        (true, true) => 2,
        (true, false) => 2 * texsize as i32 / 512,
        (false, true) => 1,
        (false, false) => texsize as i32 / 512,
    };
    ctx.style.additive = v.get(Pfv::WaveAdditive) as i32 != 0;
    for w in verts.windows(2) {
        ctx.line(w[0].0, w[0].1, w[1].0, w[1].1);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use fnp::{parse, FrameInputs, MathMode, Program};

    fn frame(src: &str) -> FrameValues {
        let mut p = Program::new(parse(src).unwrap(), MathMode::Ieee);
        p.eval_frame(&FrameInputs::default())
    }

    fn touches(v: &FrameValues, size: u32) -> Vec<Touch> {
        let mut cmds = Vec::new();
        build_overlay(v, &AudioFrame::silent(), size, &mut cmds);
        let mut t = Vec::new();
        rasterize(&cmds, size, Depth::Rgb565, &mut t);
        t
    }

    #[test]
    fn border_covers_edges() {
        let v = frame("ob_size=0.01\nob_a=1\nob_r=1\nnWaveMode=0");
        let t = touches(&v, 512);
        // of = 512*0.01*0.5 = 2 (truncated) → left strip 3 px wide, full height.
        assert!(t.iter().any(|&[i, _, _]| i == 0));
        assert!(t.iter().any(|&[i, _, _]| i == 511 * 512 + 511));
        assert!(!t.iter().any(|&[i, _, _]| i == 256 * 512 + 256));
    }

    #[test]
    fn silent_wave_mode_6_is_a_horizontal_line() {
        let v = frame("nWaveMode=6\nwave_x=0.5\nfWaveAlpha=1");
        let t = touches(&v, 512);
        assert!(!t.is_empty());
        assert!(t.iter().all(|&[i, _, _]| i / 512 == 256));
    }

    /// The GPU shapes cover exactly the pixels the reference rasteriser
    /// writes, command by command, for thousands of random lines in every
    /// style, and binning never misses a covered pixel.
    #[test]
    fn gpu_shapes_match_the_reference_pixel_for_pixel() {
        let size = 128u32;
        let mut seed = 12345u32;
        let mut rnd = |m: i32| {
            seed = seed.wrapping_mul(1664525).wrapping_add(1013904223);
            (seed >> 8) as i32 % m
        };
        let mut cmds = Vec::new();
        for n in 0..4000 {
            let style = Style {
                color: [1.0, 0.5, 0.25],
                alpha: 40,
                additive: false,
                thickness: 1 + rnd(9),
                dash: if n % 3 == 0 { 2 } else { 0 },
            };
            let shape = match n % 5 {
                0 => Shape::HLine {
                    y: rnd(160) - 16,
                    x1: rnd(160) - 16,
                    x2: rnd(160) - 16,
                },
                1 => Shape::Rect {
                    x0: rnd(140) - 6,
                    y0: rnd(140) - 6,
                    x1: rnd(140) - 6,
                    y1: rnd(140) - 6,
                },
                _ => Shape::Line {
                    x1: rnd(200) - 36,
                    y1: rnd(200) - 36,
                    x2: rnd(200) - 36,
                    y2: rnd(200) - 36,
                },
            };
            cmds.push(DrawCmd { shape, style });
        }
        let mut shapes = Vec::new();
        for c in &cmds {
            let mut reference = Vec::new();
            rasterize(std::slice::from_ref(c), size, Depth::Rgb565, &mut reference);
            let want: std::collections::BTreeSet<u32> = reference.iter().map(|t| t[0]).collect();
            gpu_shapes(std::slice::from_ref(c), size, Depth::Rgb565, &mut shapes);
            let mut got = std::collections::BTreeSet::new();
            for s in &shapes {
                for y in 0..size as i32 {
                    for x in 0..size as i32 {
                        if shape_covers(s, x, y) {
                            got.insert(y as u32 * size + x as u32);
                        }
                    }
                }
            }
            assert_eq!(got, want, "{c:?}");
            // Each pixel at most once per command (so order within a
            // command doesn't matter).
            assert_eq!(reference.len(), want.len(), "{c:?}");
            let mut bins = Bins::default();
            bin_shapes(&shapes, size, &mut bins);
            for &p in &want {
                let (x, y) = (p % size, p / size);
                let t = (y / TILE * bins.tiles_x + x / TILE) as usize;
                let listed = &bins.items[bins.offsets[t] as usize..bins.offsets[t + 1] as usize];
                assert!(!listed.is_empty(), "pixel {x},{y} not binned for {c:?}");
            }
        }
    }

    #[test]
    fn modes_without_implementation_draw_nothing() {
        for m in [0, 1, 7, 8] {
            let v = frame(&format!("nWaveMode={m}"));
            let t = touches(&v, 512);
            assert!(t.is_empty(), "mode {m}");
        }
    }
}
