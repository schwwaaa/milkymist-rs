//! CPU engine: executes a [`FramePlan`] with the reference TMU code.
//!
//! This is the ground truth the GPU engine is tested against. It is also a
//! perfectly usable (slower) renderer at 512×512.

use crate::images::Picture;
use crate::overlay::rasterize;
use crate::pixel::{round_half_even, Depth};
use crate::plan::{FramePlan, Source, Target};
use crate::tmu::{apply_touches, tmu_execute_d, TmuJob};
use fnp::{MESH_CELLS, MESH_POINTS};

/// One pass of the separable softening blur, clamp-to-edge, integer
/// weights summing to 256, rounded half to even (reference for blur.wgsl).
pub fn soften_pass(
    depth: Depth,
    src: &[u32],
    dst: &mut [u32],
    n: u32,
    kernel: &[u32],
    horizontal: bool,
) {
    let r = (kernel.len() / 2) as i32;
    let n_i = n as i32;
    for y in 0..n_i {
        for x in 0..n_i {
            let mut s = [0u32; 3];
            for (k, &w) in kernel.iter().enumerate() {
                let o = k as i32 - r;
                let (sx, sy) = if horizontal {
                    ((x + o).clamp(0, n_i - 1), y)
                } else {
                    (x, (y + o).clamp(0, n_i - 1))
                };
                let c = depth.unpack(src[(sy * n_i + sx) as usize]);
                for ch in 0..3 {
                    s[ch] += w * c[ch];
                }
            }
            dst[(y * n_i + x) as usize] = depth.pack([
                round_half_even(s[0], 8),
                round_half_even(s[1], 8),
                round_half_even(s[2], 8),
            ]);
        }
    }
}

/// Feedback + screen buffers held in system memory.
pub struct CpuEngine {
    texsize: u32,
    out_w: u32,
    out_h: u32,
    front: Vec<u32>,
    back: Vec<u32>,
    temp: Vec<u32>,
    screen: Vec<u32>,
    images: Vec<Option<Picture>>,
    video: Option<Picture>,
    osd: Option<Picture>,
    depth: Depth,
}

impl CpuEngine {
    pub fn new(texsize: u32, out_w: u32, out_h: u32) -> Self {
        let n = (texsize * texsize) as usize;
        CpuEngine {
            texsize,
            out_w,
            out_h,
            front: vec![0; n],
            back: vec![0; n],
            temp: vec![0; n],
            screen: vec![0; (out_w * out_h) as usize],
            images: Vec::new(),
            video: None,
            osd: None,
            depth: Depth::Rgb565,
        }
    }

    /// Pixel format; clears the images (old pixels mean nothing in the new
    /// format).
    pub fn set_depth(&mut self, depth: Depth) {
        self.depth = depth;
        self.front.fill(0);
        self.back.fill(0);
        self.screen.fill(0);
    }

    /// Change the output size (the screen is cleared).
    pub fn set_output_size(&mut self, w: u32, h: u32) {
        self.out_w = w;
        self.out_h = h;
        self.screen = vec![0; (w * h) as usize];
    }

    /// The patch's images, by 0-based index.
    pub fn set_images(&mut self, images: Vec<Option<Picture>>) {
        self.images = images;
    }

    /// The current camera field (720×288).
    pub fn set_video_frame(&mut self, frame: Picture) {
        self.video = Some(frame);
    }

    /// The current OSD picture.
    pub fn set_osd(&mut self, picture: Picture) {
        self.osd = Some(picture);
    }

    /// Render one frame. Afterwards [`Self::feedback`] holds the new image.
    pub fn render(&mut self, plan: &FramePlan) {
        let n = self.texsize;
        let cell = n / MESH_CELLS as u32;
        let warp = TmuJob {
            hcells: MESH_CELLS as u32,
            vcells: MESH_CELLS as u32,
            mesh_stride: MESH_POINTS as u32,
            tex_w: n,
            tex_h: n,
            wrap: plan.wrap,
            dst_w: n,
            dst_h: n,
            dst_x: 0,
            dst_y: 0,
            square_w: cell,
            square_h: cell,
            brightness: plan.brightness,
            hw_floor: plan.hw_floor,
            alpha: 63,
            additive: false,
            chroma_key: None,
        };
        tmu_execute_d(
            plan.depth,
            plan.seed,
            &warp,
            &plan.mesh,
            &self.front,
            &mut self.back,
        );
        if !plan.soften.is_empty() {
            soften_pass(
                plan.depth,
                &self.back,
                &mut self.temp,
                n,
                &plan.soften,
                true,
            );
            soften_pass(
                plan.depth,
                &self.temp,
                &mut self.back,
                n,
                &plan.soften,
                false,
            );
        }
        let mut touches = Vec::new();
        rasterize(&plan.overlay, self.texsize, plan.depth, &mut touches);
        apply_touches(plan.depth, &touches, &mut self.back);

        if plan.clear_screen {
            self.screen.fill(0);
        }
        let d = plan.depth;
        for j in &plan.jobs {
            let src: Vec<u32> = match j.source {
                Source::Feedback => self.back.clone(),
                Source::Video => match &self.video {
                    Some(p) => p.pixels_in(d).into_owned(),
                    None => continue,
                },
                Source::Image(i) => match self.images.get(i).and_then(|p| p.as_ref()) {
                    Some(p) => p.pixels_in(d).into_owned(),
                    None => continue,
                },
                Source::Osd => match &self.osd {
                    Some(p) => p.pixels_in(d).into_owned(),
                    None => continue,
                },
            };
            match j.target {
                Target::Feedback => {
                    tmu_execute_d(d, plan.seed, &j.job, &j.quad, &src, &mut self.back)
                }
                Target::Screen => {
                    tmu_execute_d(d, plan.seed, &j.job, &j.quad, &src, &mut self.screen)
                }
            }
        }
        std::mem::swap(&mut self.front, &mut self.back);
    }

    /// The latest feedback image (RGB565 per `u32`).
    pub fn feedback(&self) -> &[u32] {
        &self.front
    }

    /// The latest screen image (RGB565 per `u32`).
    pub fn screen(&self) -> &[u32] {
        &self.screen
    }
}
