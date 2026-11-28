//! Smooth mode: the presets exactly as designed, displayed at 60 fps (or
//! the display's rate).
//!
//! Every Milkymist preset describes motion **per frame** at 24 frames per
//! second: `zoom = 1.01` means "grow 1 % each frame", `decay = 0.98` "keep
//! 98 % each frame", and the waveform is stamped into the feedback image
//! once per frame. Simply running the feedback loop 60 times a second
//! changes the look: dots become streaks, more resampling blurs, the
//! hardware's rounding fades differently. So smooth mode keeps the
//! original loop and only adds frames *in between*:
//!
//! 1. **The feedback image evolves at 24 Hz, as on the hardware.** Each
//!    "tick" runs the preset's equations, warps, darkens and draws exactly
//!    like the original frame ([`mm_engine::GpuEngine::render`]).
//! 2. **Displayed frames in between are views, not new feedback.** At a
//!    point `t` (0–1) between ticks, the screen shows the current feedback
//!    image moved `t` of the way along the *next* tick's warp and darkened
//!    by `decay^t` ([`mm_engine::GpuEngine::render_between`]). At `t → 1`
//!    that is exactly where the next tick lands, so the motion is
//!    continuous. Nothing is fed back, so nothing drifts. Cost: one tick
//!    (42 ms) of delay, because the next tick's warp must be known.
//!
//! The warp mesh says where each point copies from; its offset from the
//! neutral grid is the frame's motion, so "`t` of the way" is that offset
//! scaled by `t` ([`scale_mesh`]) — zoom, rotation, drift, stretch and warp
//! at once.
//!
//! The image is stored with 10 bits per channel in this mode (`Depth::Deep30`)
//! — no RGB565 banding at 4K — with the hardware's rounding-down fade
//! reproduced on average (`mm_engine::pixel::hw_floor_loss`), so trails fade
//! as on the original.

use fnp::{MathMode, Mesh, Program};

/// The mesh of a preset that doesn't move anything, for a feedback size.
pub fn neutral_mesh(texsize: u32) -> Mesh {
    let patch = fnp::parse("zoom=1\nrot=0\nwarp=0\ndx=0\ndy=0\nsx=1\nsy=1\ncx=0.5\ncy=0.5")
        .expect("neutral patch");
    let mut p = Program::new(patch, MathMode::Pfpu);
    let v = p.eval_frame(&fnp::FrameInputs::default());
    let mut m = Mesh::default();
    p.eval_mesh(&v, texsize, &mut m);
    m
}

/// `t` of a mesh's motion (its offset from `neutral`), into `out`.
pub fn scale_mesh(mesh: &[[i32; 2]], neutral: &[[i32; 2]], t: f32, out: &mut Vec<[i32; 2]>) {
    out.clear();
    out.extend(mesh.iter().zip(neutral).map(|(p, g)| {
        [
            g[0] + ((p[0] - g[0]) as f32 * t).round() as i32,
            g[1] + ((p[1] - g[1]) as f32 * t).round() as i32,
        ]
    }));
}

/// Collects the newest [`mm_audio::FRAME_SAMPLES`] stereo samples: in
/// smooth mode the ticks come from a clock, not from the audio, and each
/// tick analyses and draws the latest 1/24 s of sound (the original
/// analysed each 2,000-sample block from scratch, so the levels are the
/// same).
#[derive(Default)]
pub struct AudioWindow {
    samples: Vec<i16>,
}

impl AudioWindow {
    pub fn push(&mut self, chunk: &[i16]) {
        self.samples.extend_from_slice(chunk);
        let n = mm_audio::FRAME_SAMPLES * 2;
        if self.samples.len() > n {
            let excess = self.samples.len() - n;
            self.samples.drain(..excess);
        }
    }

    /// The latest window, zero-padded at the start until enough has arrived.
    pub fn frame(&self) -> mm_audio::AudioFrame {
        let n = mm_audio::FRAME_SAMPLES * 2;
        let mut samples = vec![0i16; n - self.samples.len()];
        samples.extend_from_slice(&self.samples);
        mm_audio::AudioFrame { samples }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn scaling_by_zero_and_one() {
        let patch = fnp::parse("zoom=1.01\nrot=0.05\nwarp=0").unwrap();
        let mut p = Program::new(patch, MathMode::Ieee);
        let v = p.eval_frame(&fnp::FrameInputs::default());
        let mut m = Mesh::default();
        p.eval_mesh(&v, 512, &mut m);
        let n = neutral_mesh(512);
        let mut out = Vec::new();
        scale_mesh(&m.points, &n.points, 1.0, &mut out);
        assert_eq!(out, m.points);
        scale_mesh(&m.points, &n.points, 0.0, &mut out);
        assert_eq!(out, n.points);
    }

    #[test]
    fn neutral_mesh_is_a_regular_grid() {
        for size in [512u32, 4096] {
            let n = neutral_mesh(size);
            let step = (size * 64 / 32) as i32;
            for (i, p) in n.points.iter().enumerate() {
                let g = [(i % 33) as i32 * step, (i / 33) as i32 * step];
                assert!((p[0] - g[0]).abs() <= 3 && (p[1] - g[1]).abs() <= 3);
            }
        }
    }
}
