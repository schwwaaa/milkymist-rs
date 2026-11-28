//! Texture Mapping Unit: CPU reference implementation.
//!
//! The Milkymist TMU (`milkymist/cores/tmu2/`) does one job: map a source
//! RGB565 image onto a destination through a grid of rectangles, given the
//! source coordinate of each grid corner. Flickernoise uses that one job
//! for the feedback warp (32×32 grid), for stretching the result to the
//! screen (1×1 grid), and for video echo, video input and images.
//!
//! For every destination pixel the hardware:
//! 1. **Interpolates** the corner coordinates bilinearly across its
//!    rectangle with an integer stepping counter (a "DDA"): down the left
//!    and right edges, then across the row (`tmu2_vinterp.v`,
//!    `tmu2_hinterp.v`, `tmu2_geninterp18.v`).
//! 2. **Masks** the coordinate (texture wrapping) then **clamps** it
//!    (`tmu2_mask.v`, `tmu2_clamp.v`).
//! 3. Fetches four texels and **filters** with 6-bit weights, rounding half
//!    to even (`tmu2_blend.v`).
//! 4. **Darkens** by `(brightness+1)/64` (`tmu2_decay.v`).
//! 5. **Blends** into the destination with 6-bit alpha (`tmu2_alpha.v`).
//!
//! `shaders/tmu.wgsl` implements the same steps on the GPU; tests require
//! the two to agree bit for bit.

use crate::pixel::{bilinear_d, decay_d, tmu_alpha_d, Depth};

/// The integer stepping counter, in closed form.
///
/// Stepping from `a` towards `a + delta` in `div` steps, the hardware adds
/// `delta / div` each step and carries the remainder; it adds one extra unit
/// whenever the carried remainder exceeds `div / 2`. After `n` steps that is
/// `n·q + floor((n·r + div − 1 − div/2) / div)` (`q`, `r` = quotient and
/// remainder of `|delta| / div`), applied with the sign of `delta`. Being a
/// closed form, every GPU thread can compute its own pixel independently.
#[inline]
pub fn dda(delta: i32, n: u32, div: u32) -> i32 {
    let mag = delta.unsigned_abs();
    let q = mag / div;
    let r = mag % div;
    let corrections = (n * r + div - 1 - div / 2) / div;
    let v = (n * q + corrections) as i32;
    if delta >= 0 {
        v
    } else {
        -v
    }
}

/// One TMU job (the fields of `struct tmu_td` that Flickernoise uses).
#[derive(Clone, Copy, Debug)]
pub struct TmuJob {
    /// Grid size in rectangles (`hmeshlast`, `vmeshlast`).
    pub hcells: u32,
    pub vcells: u32,
    /// Row stride of the vertex array (33 for the warp mesh, 2 for scaling).
    pub mesh_stride: u32,
    /// Source image size.
    pub tex_w: u32,
    pub tex_h: u32,
    /// Wrap the source coordinates (power-of-two sizes only).
    pub wrap: bool,
    /// Destination image size.
    pub dst_w: u32,
    pub dst_h: u32,
    /// Destination offset (used to place images; 0 otherwise).
    pub dst_x: i32,
    pub dst_y: i32,
    /// Destination rectangle size (`dstsquarew/h`).
    pub square_w: u32,
    pub square_h: u32,
    /// 0–63; 63 = unchanged (0–1023 in Deep30).
    pub brightness: u32,
    /// Deep30: the hardware's rounding-down fade to reproduce
    /// (`pixel::hw_floor_loss`); `pixel::NO_FLOOR` for none.
    pub hw_floor: [u32; 3],
    /// 0–63; 63 = opaque.
    pub alpha: u32,
    pub additive: bool,
    /// Drop pixels whose filtered colour equals this RGB565 value
    /// (`tmu2_decay.v`; used for the OSD's rounded corners).
    pub chroma_key: Option<u32>,
}

impl TmuJob {
    /// Bits of the fixed-point texture coordinate. The hardware uses 18 bits
    /// for textures up to 2047 px (11 integer + 6 fraction + sign); we keep
    /// the same headroom (4× the texture size) for larger textures.
    pub fn coord_bits(&self) -> u32 {
        let size = self.tex_w.max(self.tex_h).max(2);
        let log2 = 32 - (size - 1).leading_zeros();
        log2 + 6 + 3
    }

    fn masks(&self) -> (u32, u32, u32) {
        let bits = self.coord_bits();
        let full = (1u32 << bits) - 1;
        let (hmask, vmask) = if self.wrap {
            (self.tex_w * 64 - 1, self.tex_h * 64 - 1)
        } else {
            (full, full)
        };
        (full, hmask, vmask)
    }
}

/// Run a TMU job on the CPU. `vertices` holds `[x, y]` source coordinates in
/// 1/64 texel; `src` and `dst` hold one RGB565 pixel per `u32`.
pub fn tmu_execute(job: &TmuJob, vertices: &[[i32; 2]], src: &[u32], dst: &mut [u32]) {
    tmu_execute_d(Depth::Rgb565, 0, job, vertices, src, dst)
}

/// [`tmu_execute`] in any pixel depth. `seed` varies the Deep30 decay
/// rounding from frame to frame (ignored for RGB565).
pub fn tmu_execute_d(
    depth: Depth,
    seed: u32,
    job: &TmuJob,
    vertices: &[[i32; 2]],
    src: &[u32],
    dst: &mut [u32],
) {
    let key = job.chroma_key.map(|k| depth.from_565(k));
    let bits = job.coord_bits();
    let sign_bit = 1u32 << (bits - 1);
    let (full, hmask, vmask) = job.masks();
    let sext = |v: i32| -> i32 { (v << (32 - bits)) >> (32 - bits) };
    let tex_len = (job.tex_w * job.tex_h) as usize;
    let fetch = |i: u32| -> u32 {
        let i = i as usize;
        if i < tex_len {
            src[i]
        } else {
            0
        }
    };
    let clamp = |t: u32, size: u32| -> u32 {
        let max = (size - 1) << 6;
        if t & sign_bit != 0 {
            0
        } else if (t & (sign_bit - 1)) > max {
            max
        } else {
            t
        }
    };

    for cy in 0..job.vcells {
        for cx in 0..job.hcells {
            let v = |x: u32, y: u32| vertices[(y * job.mesh_stride + x) as usize];
            let (a, b, c, d) = (v(cx, cy), v(cx + 1, cy), v(cx, cy + 1), v(cx + 1, cy + 1));
            for l in 0..job.square_h {
                for k in 0..job.square_w {
                    let px = job.dst_x + (cx * job.square_w + k) as i32;
                    let py = job.dst_y + (cy * job.square_h + l) as i32;
                    if px < 0 || py < 0 || px >= job.dst_w as i32 || py >= job.dst_h as i32 {
                        continue;
                    }
                    let mut t = [0u32; 2];
                    for axis in 0..2 {
                        let (ea, eb, ec, ed) =
                            (sext(a[axis]), sext(b[axis]), sext(c[axis]), sext(d[axis]));
                        let left = ea + dda(ec - ea, l, job.square_h);
                        let right = eb + dda(ed - eb, l, job.square_h);
                        let along = left + dda(right - left, k, job.square_w);
                        t[axis] = (along as u32) & full;
                    }
                    let tx = clamp(t[0] & hmask, job.tex_w);
                    let ty = clamp(t[1] & vmask, job.tex_h);
                    let (ix, fx) = (tx >> 6, tx & 63);
                    let (iy, fy) = (ty >> 6, ty & 63);
                    let base = iy * job.tex_w + ix;
                    let texel = bilinear_d(
                        depth,
                        fetch(base),
                        fetch(base + 1),
                        fetch(base + job.tex_w),
                        fetch(base + job.tex_w + 1),
                        fx,
                        fy,
                    );
                    if key == Some(texel) {
                        continue;
                    }
                    let di = (py as u32 * job.dst_w + px as u32) as usize;
                    let color =
                        decay_d(depth, texel, job.brightness, job.hw_floor, di as u32, seed);
                    dst[di] = tmu_alpha_d(depth, color, dst[di], job.alpha, job.additive);
                }
            }
        }
    }
}

/// Apply overlay touches in order (`setpixel_*` in `line.c`).
pub fn apply_touches(depth: Depth, touches: &[crate::overlay::Touch], fb: &mut [u32]) {
    for &[index, color, mode] in touches {
        let i = index as usize;
        fb[i] = crate::pixel::line_pixel_d(depth, color, fb[i], mode & 0x7f, (mode >> 8) & 1 != 0);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// The hardware loop, cycle by cycle (`tmu2_geninterp18.v`).
    fn dda_iterative(delta: i32, n: u32, div: u32) -> i32 {
        let mag = delta.unsigned_abs();
        let (q, r) = (mag / div, mag % div);
        let mut o: i32 = 0;
        // 18-bit two's-complement register; `~err[17]` blocks corrections
        // while it is negative.
        let mut err: i64 = 0;
        for _ in 0..n {
            err += r as i64;
            let correct = err >= 0 && err > (div / 2) as i64;
            if delta >= 0 {
                o += q as i32 + correct as i32;
            } else {
                o -= q as i32 + correct as i32;
            }
            if correct {
                err -= div as i64;
            }
        }
        o
    }

    #[test]
    fn dda_closed_form_matches_hardware_loop() {
        for div in [1, 2, 3, 15, 16, 17, 32, 64, 480, 640, 1024] {
            for delta in
                (-3000..3000)
                    .step_by(7)
                    .chain([0, 1, -1, div as i32 / 2, -(div as i32 / 2)])
            {
                for n in 0..div {
                    assert_eq!(
                        dda(delta, n, div),
                        dda_iterative(delta, n, div),
                        "delta {delta} n {n} div {div}"
                    );
                }
            }
        }
    }

    #[test]
    fn identity_warp_copies_image() {
        let size = 64u32;
        let src: Vec<u32> = (0..size * size)
            .map(|i| i.wrapping_mul(2654435761) & 0xffff)
            .collect();
        let cells = 4u32;
        let sq = size / cells;
        let verts: Vec<[i32; 2]> = (0..=cells)
            .flat_map(|y| (0..=cells).map(move |x| [(x * sq * 64) as i32, (y * sq * 64) as i32]))
            .collect();
        let job = TmuJob {
            hcells: cells,
            vcells: cells,
            mesh_stride: cells + 1,
            tex_w: size,
            tex_h: size,
            wrap: false,
            dst_w: size,
            dst_h: size,
            dst_x: 0,
            dst_y: 0,
            square_w: sq,
            square_h: sq,
            brightness: 63,
            hw_floor: crate::pixel::NO_FLOOR,
            alpha: 63,
            additive: false,
            chroma_key: None,
        };
        let mut dst = vec![0u32; (size * size) as usize];
        tmu_execute(&job, &verts, &src, &mut dst);
        assert_eq!(dst, src);
    }
}
