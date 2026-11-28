//! Per-frame rendering decisions (`raster.c`, `osd.c`), independent of
//! CPU/GPU.
//!
//! A [`FramePlan`] holds everything the engines need for one frame:
//!
//! 1. the warp mesh and darkening level (feedback → new feedback),
//! 2. optional HD softening of the new feedback image,
//! 3. the overlay shapes (waves, borders, dots),
//! 4. an ordered list of TMU [`Job`]s: camera and images into the feedback
//!    image, then stretch to the screen, video echo and the on-screen display.
//!
//! [`crate::CpuEngine`] and [`crate::GpuEngine`] execute the same plan, so
//! they can be compared bit for bit.

use crate::images::{VIDEO_H, VIDEO_W};
use crate::overlay::{build_overlay, DrawCmd};
use crate::pixel::Depth;
use crate::tmu::TmuJob;
use fnp::{FrameValues, Mesh, Pfv};
use mm_audio::AudioFrame;

/// Where a job reads its pixels.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Source {
    /// The feedback image just rendered this frame.
    Feedback,
    /// The current camera field (720×288).
    Video,
    /// A patch image, by 0-based index into the patch's image list.
    Image(usize),
    /// The on-screen-display picture.
    Osd,
}

/// Where a job writes.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Target {
    Feedback,
    Screen,
}

/// One TMU blit.
#[derive(Clone, Copy, Debug)]
pub struct Job {
    pub source: Source,
    pub target: Target,
    pub job: TmuJob,
    pub quad: [[i32; 2]; 4],
}

/// Everything needed to render one frame.
#[derive(Clone, Debug, Default)]
pub struct FramePlan {
    /// 33×33 warp coordinates (1/64 texel).
    pub mesh: Vec<[i32; 2]>,
    /// TMU brightness for the warp: 0–63 in RGB565 (63 = no darkening),
    /// 0–1023 in Deep30.
    pub brightness: u32,
    /// Pixel format of the frame.
    pub depth: Depth,
    /// Deep30: the hardware's rounding-down fade (`pixel::hw_floor_loss`).
    pub hw_floor: [u32; 3],
    /// Changes every frame: varies the Deep30 decay rounding.
    pub seed: u32,
    /// `bTexWrap`.
    pub wrap: bool,
    /// HD softening kernel (odd length, weights sum to 256), or empty.
    pub soften: Vec<u32>,
    /// Overlay drawing commands (waves, borders, motion vectors), in order.
    pub overlay: Vec<DrawCmd>,
    /// TMU jobs after the overlay, in order.
    pub jobs: Vec<Job>,
    /// Clear the screen to black first (when the picture doesn't cover it).
    pub clear_screen: bool,
}

impl FramePlan {
    /// Number of camera/image blits into the feedback image.
    pub fn layer_count(&self) -> usize {
        self.jobs
            .iter()
            .filter(|j| j.target == Target::Feedback)
            .count()
    }
}

/// How the square feedback image is placed on the output.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Aspect {
    /// Stretch to fill the output, like the original (4:3 on a VGA monitor).
    #[default]
    Stretch,
    /// Keep a 4:3 picture, black bars on the sides (or top/bottom).
    Fit43,
    /// Keep 4:3 proportions and fill the output, cropping the excess.
    Fill43,
}

/// On-screen display geometry (`osd.c`), at 640×480.
pub const OSD_W: u32 = 600;
pub const OSD_H: u32 = 82;
const OSD_DURATION: i32 = 90;
const OSD_MAX_ALPHA: i32 = 40;

/// TMU alpha from a 0–1 patch value: `64·a − 1`, at most 63; `None` if ≤ 0.
fn layer_alpha(a: f32) -> Option<u32> {
    let alpha = ((64.0 * a as f64) as i32 - 1).min(63);
    (alpha > 0).then_some(alpha as u32)
}

/// Corners covering a whole `w × h` source image.
fn full_quad(w: u32, h: u32) -> [[i32; 2]; 4] {
    let (w, h) = ((w << 6) as i32, (h << 6) as i32);
    [[0, 0], [w, 0], [0, h], [w, h]]
}

/// Gaussian kernel (weights sum to 256) that adds the per-frame blur a
/// 512² feedback image would have had. Bilinear resampling at a random
/// sub-texel offset blurs by a variance of 1/6 texel² per axis on average;
/// at `texsize = 512·S` that is S² times less in picture terms, so we add
/// `σ² = (S² − 1)/6` texel². Empty at 512 and below.
pub fn soften_kernel(texsize: u32) -> Vec<u32> {
    soften_kernel_scaled(texsize, 1.0)
}

/// Deep30 decay for `frac` of an original frame of a preset whose decay is
/// `decay` per original frame: the TMU brightness (0–1023, multiplier
/// `decay^frac`) and the hardware rounding-down fade to add
/// ([`crate::pixel::hw_floor_loss`]).
pub fn deep_decay(decay: f64, frac: f64) -> (u32, [u32; 3]) {
    let k = (decay.max(0.0).powf(frac) * 1024.0).round() as i32;
    let brightness = (k - 1).clamp(0, 1023) as u32;
    // The hardware multiplier: 64·decay with error diffusion, i.e. B or B+1.
    let x = (decay * 64.0).clamp(0.0, 64.0);
    let (b, p) = if x < 1.0 {
        (1, 0)
    } else {
        let b = x.floor();
        (b as u32, ((x - b) * 1024.0).round().min(1023.0) as u32)
    };
    let p = if b >= 64 { 0 } else { p };
    (brightness, [b, p, (frac * 1024.0).round() as u32])
}

/// [`soften_kernel`] for a frame that covers `frame_scale` original frames
/// (24/fps): the 512-equivalent blur per *second* is kept, so each frame
/// gets `frame_scale` of it, minus the bilinear blur the frame already has.
pub fn soften_kernel_scaled(texsize: u32, frame_scale: f64) -> Vec<u32> {
    let s = texsize as f64 / 512.0;
    let var = (frame_scale * s * s - 1.0) / 6.0;
    if s <= 1.0 || var <= 0.05 {
        return Vec::new();
    }
    let radius = ((3.0 * var.sqrt()).ceil() as i32).clamp(1, 31);
    let raw: Vec<f64> = (-radius..=radius)
        .map(|i| (-(i * i) as f64 / (2.0 * var)).exp())
        .collect();
    let sum: f64 = raw.iter().sum();
    let mut w: Vec<u32> = raw
        .iter()
        .map(|v| (v / sum * 256.0).round() as u32)
        .collect();
    let total: u32 = w.iter().sum();
    let mid = radius as usize;
    w[mid] = (w[mid] as i64 + 256 - total as i64) as u32;
    w
}

/// Turns patch values into frame plans. Holds the state that spans frames:
/// the decay error accumulator and the OSD fade.
#[derive(Clone, Debug)]
pub struct Planner {
    texsize: u32,
    out_w: u32,
    out_h: u32,
    aspect: Aspect,
    soften: bool,
    brightness_error: f32,
    image_sizes: Vec<Option<(u32, u32)>>,
    video: bool,
    osd_timer: i32,
    osd_alpha: i32,
    osd_size: (u32, u32),
    depth: Depth,
    /// Original frames per rendered frame (24 / fps); 1 at 24 fps.
    frame_scale: f32,
    /// Fractional 24 Hz clock for the OSD fade.
    osd_clock: f32,
    seed: u32,
}

impl Planner {
    /// A planner for a 640×480 output (the original's default).
    pub fn new(texsize: u32) -> Self {
        Planner {
            texsize,
            out_w: 640,
            out_h: 480,
            aspect: Aspect::Stretch,
            soften: false,
            brightness_error: 0.0,
            image_sizes: Vec::new(),
            video: false,
            osd_timer: 0,
            osd_alpha: 0,
            osd_size: (OSD_W, OSD_H),
            depth: Depth::Rgb565,
            frame_scale: 1.0,
            osd_clock: 0.0,
            seed: 0,
        }
    }

    /// Pixel format (RGB565 = the original).
    pub fn set_depth(&mut self, depth: Depth) {
        self.depth = depth;
    }

    /// Original (24 fps) frames per rendered frame: 24 / fps. Affects the
    /// HD softening per frame and the OSD timing; 1.0 = the original.
    pub fn set_frame_scale(&mut self, k: f32) {
        self.frame_scale = k.clamp(0.05, 1.0);
    }

    pub fn texsize(&self) -> u32 {
        self.texsize
    }

    /// Output size and how the picture is placed on it.
    pub fn set_output(&mut self, w: u32, h: u32, aspect: Aspect) {
        self.out_w = w.max(1);
        self.out_h = h.max(1);
        self.aspect = aspect;
    }

    pub fn output(&self) -> (u32, u32, Aspect) {
        (self.out_w, self.out_h, self.aspect)
    }

    /// Enable HD softening (no effect at 512).
    pub fn set_soften(&mut self, on: bool) {
        self.soften = on;
    }

    /// Sizes of the patch's images, by 0-based index (`None` = failed to load).
    pub fn set_image_sizes(&mut self, sizes: Vec<Option<(u32, u32)>>) {
        self.image_sizes = sizes;
    }

    /// Whether a camera (or stand-in) frame is available.
    pub fn set_video_available(&mut self, available: bool) {
        self.video = available;
    }

    /// Start showing the OSD (`osd_event`). The caller uploads the picture,
    /// built with [`crate::osd::osd_picture`] at [`Self::osd_scale`].
    pub fn show_osd(&mut self, picture_size: (u32, u32)) {
        self.osd_size = picture_size;
        self.osd_timer = OSD_DURATION;
    }

    /// Scale of the OSD picture for the current output (1 at 480 lines).
    pub fn osd_scale(&self) -> u32 {
        (self.out_h / 480).max(1)
    }

    /// The rectangle the picture occupies on the output, and the source
    /// corners, for the current aspect mode.
    fn placement(&self, quad: [[i32; 2]; 4]) -> ((i32, i32, u32, u32), [[i32; 2]; 4]) {
        let (w, h) = (self.out_w, self.out_h);
        match self.aspect {
            Aspect::Stretch => ((0, 0, w, h), quad),
            Aspect::Fit43 => if w * 3 > h * 4 {
                let pw = h * 4 / 3;
                (((w - pw) / 2) as i32, 0, pw, h)
            } else {
                let ph = w * 3 / 4;
                (0, ((h - ph) / 2) as i32, w, ph)
            }
            .pipe(|r| (r, quad)),
            Aspect::Fill43 => {
                // Show the central part of the source so that its 4:3
                // proportions are kept when filling w × h.
                let full = (self.texsize << 6) as i64;
                let crop = |q: [[i32; 2]; 4], axis: usize, keep_num: i64, keep_den: i64| {
                    let lo = full * (keep_den - keep_num) / (2 * keep_den);
                    q.map(|mut p| {
                        p[axis] = (lo + p[axis] as i64 * keep_num / keep_den) as i32;
                        p
                    })
                };
                let q = if w * 3 > h * 4 {
                    // Wider than 4:3: keep (4/3)/(w/h) of the height.
                    crop(quad, 1, 4 * h as i64, 3 * w as i64)
                } else {
                    crop(quad, 0, 3 * w as i64, 4 * h as i64)
                };
                ((0, 0, w, h), q)
            }
        }
    }

    /// Build the plan for one frame.
    pub fn plan(
        &mut self,
        values: &FrameValues,
        mesh: &Mesh,
        audio: &AudioFrame,
        out: &mut FramePlan,
    ) {
        out.depth = self.depth;
        self.seed = self.seed.wrapping_add(1);
        out.seed = self.seed;
        match self.depth {
            Depth::Rgb565 => {
                // Decay → integer brightness with error diffusion (raster_task).
                self.brightness_error += values.get(Pfv::Decay);
                let ib = (64.0 * self.brightness_error as f64) as i32;
                self.brightness_error = (self.brightness_error as f64 - ib as f64 / 64.0) as f32;
                out.brightness = (ib - 1).clamp(0, 63) as u32;
            }
            Depth::Deep30 => {
                // `decay` is per rendered frame; the hardware's rounding
                // depends on the preset's own decay, per original frame.
                let decay = values.get(Pfv::Decay) as f64;
                let fs = self.frame_scale as f64;
                let orig = if decay > 0.0 {
                    decay.powf(1.0 / fs)
                } else {
                    0.0
                };
                let (_, floor) = deep_decay(orig, fs);
                // 10-bit multiplier; the per-pixel random rounding in the
                // TMU makes the average exact, so no error diffusion.
                let k = (decay * 1024.0).round() as i32;
                out.brightness = (k - 1).clamp(0, 1023) as u32;
                out.hw_floor = floor;
            }
        }

        out.wrap = values.get(Pfv::TexWrap) != 0.0;
        out.mesh.clear();
        out.mesh.extend_from_slice(&mesh.points);
        out.soften = if self.soften {
            soften_kernel_scaled(self.texsize, self.frame_scale as f64)
        } else {
            Vec::new()
        };
        build_overlay(values, audio, self.texsize, &mut out.overlay);
        out.jobs.clear();

        let n = self.texsize;
        // Camera (video()).
        if self.video {
            if let Some(alpha) = layer_alpha(values.get(Pfv::VideoA)) {
                out.jobs.push(Job {
                    source: Source::Video,
                    target: Target::Feedback,
                    job: TmuJob {
                        hcells: 1,
                        vcells: 1,
                        mesh_stride: 2,
                        tex_w: VIDEO_W,
                        tex_h: VIDEO_H,
                        wrap: false,
                        dst_w: n,
                        dst_h: n,
                        dst_x: 0,
                        dst_y: 0,
                        square_w: n,
                        square_h: n,
                        brightness: self.depth.full_brightness(),
                        hw_floor: crate::pixel::NO_FLOOR,
                        alpha,
                        additive: true,
                        chroma_key: None,
                    },
                    quad: full_quad(VIDEO_W, VIDEO_H),
                });
            }
        }
        // Images (images()).
        let slots = [
            (
                Pfv::Image1A,
                Pfv::Image1X,
                Pfv::Image1Y,
                Pfv::Image1Zoom,
                Pfv::Image1Index,
            ),
            (
                Pfv::Image2A,
                Pfv::Image2X,
                Pfv::Image2Y,
                Pfv::Image2Zoom,
                Pfv::Image2Index,
            ),
        ];
        let scale = (n / 512).max(1) as i32;
        for (pa, px, py, pz, pi) in slots {
            let index = values.get(pi) as i32;
            if index < 0 || values.get(pa) == 0.0 {
                continue;
            }
            let Some(Some((w, h))) = self.image_sizes.get(index as usize).copied() else {
                continue;
            };
            let Some(alpha) = layer_alpha(values.get(pa)) else {
                continue;
            };
            let ft = n as f32;
            let dx = (ft * values.get(px)) as i32;
            let dy = (ft * values.get(py)) as i32;
            let mut sx = (w as f32 * values.get(pz)) as i32;
            let mut sy = (h as f32 * values.get(pz)) as i32;
            sy = sy * 4 / 3;
            sx *= scale;
            sy *= scale;
            let limit = 8 * n as i32;
            if sx <= 0 || sy <= 0 || sx > limit || sy > limit {
                continue;
            }
            out.jobs.push(Job {
                source: Source::Image(index as usize),
                target: Target::Feedback,
                job: TmuJob {
                    hcells: 1,
                    vcells: 1,
                    mesh_stride: 2,
                    tex_w: w,
                    tex_h: h,
                    wrap: false,
                    dst_w: n,
                    dst_h: n,
                    dst_x: dx - (sx >> 1),
                    dst_y: dy - (sy >> 1),
                    square_w: sx as u32,
                    square_h: sy as u32,
                    brightness: self.depth.full_brightness(),
                    hw_floor: crate::pixel::NO_FLOOR,
                    alpha,
                    additive: true,
                    chroma_key: None,
                },
                quad: full_quad(w, h),
            });
        }

        // Stretch to the screen.
        let full = (n << 6) as i32;
        let ((rx, ry, rw, rh), quad) = self.placement([[0, 0], [full, 0], [0, full], [full, full]]);
        out.clear_screen = (rw, rh) != (self.out_w, self.out_h);
        let screen_job = |alpha| TmuJob {
            hcells: 1,
            vcells: 1,
            mesh_stride: 2,
            tex_w: n,
            tex_h: n,
            wrap: false,
            dst_w: self.out_w,
            dst_h: self.out_h,
            dst_x: rx,
            dst_y: ry,
            square_w: rw,
            square_h: rh,
            brightness: self.depth.full_brightness(),
            hw_floor: crate::pixel::NO_FLOOR,
            alpha,
            additive: false,
            chroma_key: None,
        };
        out.jobs.push(Job {
            source: Source::Feedback,
            target: Target::Screen,
            job: screen_job(63),
            quad,
        });

        // Video echo (init_vecho_vertices).
        let alpha = ((64.0 * values.get(Pfv::VideoEchoAlpha) as f64) as i32 - 1).min(63);
        if alpha > 0 {
            let zoom = values.get(Pfv::VideoEchoZoom) as f64;
            let a = ((32.0 - 32.0 / zoom) * n as f64) as i32;
            let b = full - a;
            let o = values.get(Pfv::VideoEchoOrientation) as i32;
            let (xl, xr) = if o == 1 || o == 3 { (b, a) } else { (a, b) };
            let (yt, yb) = if o == 2 || o == 3 { (b, a) } else { (a, b) };
            let (_, quad) = self.placement([[xl, yt], [xr, yt], [xl, yb], [xr, yb]]);
            out.jobs.push(Job {
                source: Source::Feedback,
                target: Target::Screen,
                job: screen_job(alpha as u32),
                quad,
            });
        }

        // On-screen display (osd_per_frame): fade in by 4, hold, fade out by 1.
        // The fade steps at the original 24 Hz whatever the frame rate.
        self.osd_clock += self.frame_scale;
        while self.osd_clock >= 1.0 - 1e-6 {
            self.osd_clock -= 1.0;
            if self.osd_timer > 0 {
                self.osd_timer -= 1;
                self.osd_alpha = (self.osd_alpha + 4).min(OSD_MAX_ALPHA);
            } else {
                self.osd_alpha = (self.osd_alpha - 1).max(0);
            }
        }
        if self.osd_alpha > 0 {
            let (ow, oh) = self.osd_size;
            let scale = self.osd_scale() as i32;
            out.jobs.push(Job {
                source: Source::Osd,
                target: Target::Screen,
                job: TmuJob {
                    hcells: 1,
                    vcells: 1,
                    mesh_stride: 2,
                    tex_w: ow,
                    tex_h: oh,
                    wrap: false,
                    dst_w: self.out_w,
                    dst_h: self.out_h,
                    dst_x: (self.out_w as i32 - ow as i32) >> 1,
                    dst_y: self.out_h as i32 - oh as i32 - 20 * scale,
                    square_w: ow,
                    square_h: oh,
                    brightness: self.depth.full_brightness(),
                    hw_floor: crate::pixel::NO_FLOOR,
                    alpha: self.osd_alpha as u32,
                    additive: false,
                    chroma_key: Some(crate::osd::OSD_CHROMAKEY),
                },
                quad: full_quad(ow, oh),
            });
        }
    }
}

/// Small helper so a value can be passed through a closure inline.
trait Pipe: Sized {
    fn pipe<T>(self, f: impl FnOnce(Self) -> T) -> T {
        f(self)
    }
}
impl<T> Pipe for T {}

#[cfg(test)]
mod tests {
    use super::*;
    use fnp::{parse, FrameInputs, MathMode, Program};

    fn values(src: &str) -> FrameValues {
        let mut p = Program::new(parse(src).unwrap(), MathMode::Ieee);
        p.eval_frame(&FrameInputs::default())
    }

    #[test]
    fn decay_dithers_to_its_average() {
        let v = values("fDecay=0.98");
        let mut planner = Planner::new(512);
        let mut plan = FramePlan::default();
        let mut total = 0.0;
        for _ in 0..640 {
            planner.plan(&v, &Mesh::default(), &AudioFrame::silent(), &mut plan);
            total += (plan.brightness + 1) as f64 / 64.0;
        }
        assert!((total / 640.0 - 0.98).abs() < 0.002, "{}", total / 640.0);
    }

    #[test]
    fn soften_kernel_shape() {
        assert!(soften_kernel(512).is_empty());
        for n in [1024, 2048, 4096, 8192] {
            let k = soften_kernel(n);
            assert_eq!(k.iter().sum::<u32>(), 256, "{n}");
            assert_eq!(k.len() % 2, 1);
            let m = k.len() / 2;
            assert!(k[m] >= k[0] && k[0] == k[k.len() - 1]);
        }
    }

    #[test]
    fn fit_mode_pillarboxes_16_9() {
        let v = values("");
        let mut planner = Planner::new(512);
        planner.set_output(1920, 1080, Aspect::Fit43);
        let mut plan = FramePlan::default();
        planner.plan(&v, &Mesh::default(), &AudioFrame::silent(), &mut plan);
        let s = plan
            .jobs
            .iter()
            .find(|j| j.target == Target::Screen)
            .unwrap();
        assert_eq!(
            (s.job.dst_x, s.job.square_w, s.job.square_h),
            (240, 1440, 1080)
        );
        assert!(plan.clear_screen);
    }

    #[test]
    fn fill_mode_crops_height_on_wide_output() {
        let v = values("");
        let mut planner = Planner::new(512);
        planner.set_output(1920, 1080, Aspect::Fill43);
        let mut plan = FramePlan::default();
        planner.plan(&v, &Mesh::default(), &AudioFrame::silent(), &mut plan);
        let s = plan
            .jobs
            .iter()
            .find(|j| j.target == Target::Screen)
            .unwrap();
        let full = 512 * 64;
        // Keep (4/3)/(16/9) = 3/4 of the height, centred.
        assert_eq!(s.quad[0], [0, full / 8]);
        assert_eq!(s.quad[3], [full, full * 7 / 8]);
        assert!(!plan.clear_screen);
    }

    #[test]
    fn osd_fades_in_holds_and_out() {
        let v = values("");
        let mut planner = Planner::new(512);
        let mut plan = FramePlan::default();
        planner.show_osd((OSD_W, OSD_H));
        let mut alphas = Vec::new();
        for _ in 0..200 {
            planner.plan(&v, &Mesh::default(), &AudioFrame::silent(), &mut plan);
            alphas.push(
                plan.jobs
                    .iter()
                    .find(|j| j.source == Source::Osd)
                    .map_or(0, |j| j.job.alpha),
            );
        }
        assert_eq!(&alphas[..3], &[4, 8, 12]);
        assert_eq!(alphas[89], 40);
        assert_eq!(alphas[90], 39);
        assert_eq!(alphas[130], 0);
    }
}
