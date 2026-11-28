//! RGB565 pixel helpers and the TMU's integer pixel arithmetic.
//!
//! Everything here is the reference ("golden") definition of how a pixel is
//! computed. The WGSL shaders implement the same functions; tests compare
//! the two bit for bit.

/// Split an RGB565 word into its 5/6/5-bit channels.
/// Pixel format of the feedback and screen images.
///
/// * `Rgb565` — the Milkymist's: 5/6/5 bits, all arithmetic bit-exact with
///   the hardware.
/// * `Deep30` — 10/10/10 bits (1,024 levels per channel), for the smooth
///   high-frame-rate mode: per-frame changes are 2.5× smaller at 60 fps
///   than at 24, and 5–6 bits cannot represent them (see `docs/ENGINE.md`).
///
/// Both pack into one `u32`, so buffers and bandwidth are the same.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Depth {
    #[default]
    Rgb565,
    Deep30,
}

impl Depth {
    /// Bits per channel (r, g, b).
    pub const fn bits(self) -> [u32; 3] {
        match self {
            Depth::Rgb565 => [5, 6, 5],
            Depth::Deep30 => [10, 10, 10],
        }
    }

    /// Largest value per channel.
    pub const fn max(self) -> [u32; 3] {
        let b = self.bits();
        [(1 << b[0]) - 1, (1 << b[1]) - 1, (1 << b[2]) - 1]
    }

    #[inline]
    pub fn unpack(self, c: u32) -> [u32; 3] {
        let [_, bg, bb] = self.bits();
        let m = self.max();
        [(c >> (bg + bb)) & m[0], (c >> bb) & m[1], c & m[2]]
    }

    #[inline]
    pub fn pack(self, v: [u32; 3]) -> u32 {
        let [_, bg, bb] = self.bits();
        let m = self.max();
        ((v[0] & m[0]) << (bg + bb)) | ((v[1] & m[1]) << bb) | (v[2] & m[2])
    }

    /// Float colour → pixel, with the C conversion of `float_to_rgb565`
    /// (truncation, negative/NaN → 0, saturate).
    pub fn from_float(self, r: f32, g: f32, b: f32) -> u32 {
        let m = self.max();
        let conv = |v: f32, max: u32| -> u32 {
            let x = max as f64 * v as f64;
            if x.is_nan() || x <= 0.0 {
                0
            } else {
                (x.min(u32::MAX as f64) as u32).min(max)
            }
        };
        self.pack([conv(r, m[0]), conv(g, m[1]), conv(b, m[2])])
    }

    /// An RGB565 value (e.g. the OSD chroma key) in this format.
    pub fn from_565(self, c: u32) -> u32 {
        match self {
            Depth::Rgb565 => c,
            Depth::Deep30 => {
                let [r, g, b] = unpack(c);
                // Bit replication: 31 → 1023, 63 → 1023, 0 → 0.
                self.pack([(r << 5) | r, (g << 4) | (g >> 2), (b << 5) | b])
            }
        }
    }

    /// 8-bit RGB → pixel. RGB565 truncates (as the camera path did);
    /// Deep30 scales with rounding.
    pub fn from_rgb8(self, [r, g, b]: [u8; 3]) -> u32 {
        match self {
            Depth::Rgb565 => pack(r as u32 >> 3, g as u32 >> 2, b as u32 >> 3),
            Depth::Deep30 => {
                let s = |v: u8| (v as u32 * 1023 + 127) / 255;
                self.pack([s(r), s(g), s(b)])
            }
        }
    }

    /// Pixel → 8-bit RGB (what a screenshot shows).
    pub fn to_rgb8(self, c: u32) -> [u8; 3] {
        match self {
            Depth::Rgb565 => to_rgb8(c),
            Depth::Deep30 => {
                let [r, g, b] = self.unpack(c);
                let s = |v: u32| ((v * 255 + 511) / 1023) as u8;
                [s(r), s(g), s(b)]
            }
        }
    }

    /// Bits of the decay brightness (`brightness + 1` is the multiplier
    /// over `2^bits`): 6 on the Milkymist, 10 in Deep30.
    pub const fn decay_bits(self) -> u32 {
        match self {
            Depth::Rgb565 => 6,
            Depth::Deep30 => 10,
        }
    }

    /// TMU brightness that leaves colours unchanged: 63 (RGB565), 1023
    /// (Deep30).
    pub const fn full_brightness(self) -> u32 {
        (1 << self.decay_bits()) - 1
    }
}

/// Per-pixel, per-frame random number for unbiased rounding in Deep30
/// (identical integer hash in `tmu.wgsl`).
#[inline]
pub fn dither_hash(index: u32, seed: u32) -> u32 {
    let mut h = index.wrapping_mul(0x9E37_79B1) ^ seed.wrapping_mul(0x85EB_CA6B);
    h ^= h >> 16;
    h = h.wrapping_mul(0x7FEB_352D);
    h ^= h >> 15;
    h = h.wrapping_mul(0x846C_A68B);
    h ^= h >> 16;
    h
}

#[inline]
pub fn unpack(c: u32) -> [u32; 3] {
    [(c >> 11) & 31, (c >> 5) & 63, c & 31]
}

/// Join 5/6/5-bit channels (`MAKERGB565`; channels are masked, not clamped).
#[inline]
pub fn pack(r: u32, g: u32, b: u32) -> u32 {
    ((r & 31) << 11) | ((g & 63) << 5) | (b & 31)
}

/// `float_to_rgb565` from `color.h`: truncate, clamp at the top.
/// Negative / NaN inputs are undefined in C; we map them to 0.
pub fn float_to_rgb565(r: f32, g: f32, b: f32) -> u32 {
    let conv = |v: f32, max: f32| -> u32 {
        let x = max as f64 * v as f64;
        if x.is_nan() || x <= 0.0 {
            0
        } else {
            (x.min(u32::MAX as f64) as u32).min(max as u32)
        }
    };
    pack(conv(r, 31.0), conv(g, 63.0), conv(b, 31.0))
}

/// Expand RGB565 to 8-bit RGB for viewing (bit replication).
#[inline]
pub fn to_rgb8(c: u32) -> [u8; 3] {
    let [r, g, b] = unpack(c);
    [
        ((r << 3) | (r >> 2)) as u8,
        ((g << 2) | (g >> 4)) as u8,
        ((b << 3) | (b >> 2)) as u8,
    ]
}

/// Divide by 2^`shift` with round-half-to-even, as `tmu2_blend.v` /
/// `tmu2_alpha.v` do: `q + (bit[shift-1] & (lower_bits_nonzero | q_lsb))`.
#[inline]
pub fn round_half_even(s: u32, shift: u32) -> u32 {
    let q = s >> shift;
    let half = (s >> (shift - 1)) & 1;
    let rest = s & ((1 << (shift - 1)) - 1);
    q + (half & ((rest != 0) as u32 | (q & 1)))
}

/// Bilinear blend of four RGB565 texels with 6-bit fractions (`tmu2_blend.v`).
pub fn bilinear(a: u32, b: u32, c: u32, d: u32, fx: u32, fy: u32) -> u32 {
    let (ix, iy) = (64 - fx, 64 - fy);
    let w = [ix * iy, fx * iy, ix * fy, fx * fy];
    let px = [unpack(a), unpack(b), unpack(c), unpack(d)];
    let mut out = [0u32; 3];
    for ch in 0..3 {
        let s: u32 = (0..4).map(|k| w[k] * px[k][ch]).sum();
        out[ch] = round_half_even(s, 12);
    }
    pack(out[0], out[1], out[2])
}

/// Darken by `(brightness+1)/64`, rounding down (`tmu2_decay.v`).
#[inline]
pub fn decay(c: u32, brightness: u32) -> u32 {
    let [r, g, b] = unpack(c);
    let k = brightness + 1;
    pack((k * r) >> 6, (k * g) >> 6, (k * b) >> 6)
}

/// Blend a source pixel over a destination pixel (`tmu2_alpha.v`).
/// `alpha` is 0–63; 63 is fully opaque.
pub fn tmu_alpha(src: u32, dst: u32, alpha: u32, additive: bool) -> u32 {
    let s = unpack(src);
    let d = unpack(dst);
    let dk = if additive { 64 } else { 63 - alpha };
    let mut out = [0u32; 3];
    let maxes = [31, 63, 31];
    for ch in 0..3 {
        let v = round_half_even((alpha + 1) * s[ch] + dk * d[ch], 6);
        out[ch] = v.min(maxes[ch]); // overflow bit ORs all ones = saturate
    }
    pack(out[0], out[1], out[2])
}

/// Software pixel write from `line.c` (`setpixel_*`). `alpha` ≥ 64 means
/// opaque.
pub fn line_pixel(src: u32, dst: u32, alpha: u32, additive: bool) -> u32 {
    let s = unpack(src);
    let d = unpack(dst);
    let maxes = [31, 63, 31];
    let mut out = [0u32; 3];
    for ch in 0..3 {
        out[ch] = match (additive, alpha >= 64) {
            (true, true) => (s[ch] + d[ch]).min(maxes[ch]),
            (true, false) => (((s[ch] * alpha) >> 6) + d[ch]).min(maxes[ch]),
            (false, true) => s[ch],
            (false, false) => ((s[ch] * alpha) >> 6) + ((d[ch] * (64 - alpha)) >> 6),
        };
    }
    pack(out[0], out[1], out[2])
}

/// Bilinear filter in any depth (6-bit weights, round half to even).
pub fn bilinear_d(depth: Depth, a: u32, b: u32, c: u32, d: u32, fx: u32, fy: u32) -> u32 {
    let (ix, iy) = (64 - fx, 64 - fy);
    let w = [ix * iy, fx * iy, ix * fy, fx * fy];
    let px = [
        depth.unpack(a),
        depth.unpack(b),
        depth.unpack(c),
        depth.unpack(d),
    ];
    let mut out = [0u32; 3];
    for ch in 0..3 {
        let s: u32 = (0..4).map(|k| w[k] * px[k][ch]).sum();
        out[ch] = round_half_even(s, 12);
    }
    depth.pack(out)
}

/// Decay in any depth. RGB565: `(brightness+1)·c >> 6` (always rounds down,
/// as the hardware). Deep30: `(brightness+1)·c >> 10` rounded up or down at
/// random in proportion to the remainder, so the average is exact — a
/// floor would darken small values much faster than intended at 60 fps.
///
/// `floor` adds back, in Deep30, the darkening the hardware's rounding down
/// causes (see [`hw_floor_loss`]); [`NO_FLOOR`] leaves it out.
pub fn decay_d(
    depth: Depth,
    c: u32,
    brightness: u32,
    floor: [u32; 3],
    index: u32,
    seed: u32,
) -> u32 {
    match depth {
        Depth::Rgb565 => decay(c, brightness),
        Depth::Deep30 => {
            let v = depth.unpack(c);
            let k = brightness + 1;
            let h = dither_hash(index, seed);
            let mut out = [0u32; 3];
            for ch in 0..3 {
                let r = (h >> (ch as u32 * 10)) & 1023;
                let t = v[ch] * k;
                let t = t - t.min(hw_floor_loss(v[ch], ch, floor));
                out[ch] = (t + r) >> 10;
            }
            depth.pack(out)
        }
    }
}

/// `floor` for frames with no darkening from rounding.
pub const NO_FLOOR: [u32; 3] = [64, 0, 0];

/// The hardware's decay, `(B·c) >> 6`, rounds *down*: on top of the
/// multiplication it takes `frac(B·c / 64)` of a level away each frame — up
/// to a whole level for dim pixels. Presets were designed with that extra
/// fade (it is what clears faint trails), so Deep30 reproduces its average:
///
/// * `floor = [B, p, k]`: the hardware multiplier is `B` (1–64) or, with
///   probability `p`/1024, `B+1` (its error diffusion); `k`/1024 is the
///   share of an original frame this frame stands for (smooth mode);
/// * `v` is a Deep30 channel; it sits between hardware levels `n` and `n+1`,
///   so the loss is interpolated between those two levels' losses.
///
/// Returns the loss in Deep30 units × 1024 (the scale of `v·(brightness+1)`).
pub fn hw_floor_loss(v: u32, ch: usize, floor: [u32; 3]) -> u32 {
    let [b, p, k] = floor;
    if k == 0 || (b >= 64 && p == 0) {
        return 0;
    }
    let m = if ch == 1 { 63 } else { 31 };
    let x = v * m; // hardware level × 1023
    let (n, f) = (x / 1023, x % 1023);
    // Loss at level n for multiplier b, in 1/64 level × 1023.
    let at = |n: u32, b: u32| ((n * b) & 63) * (1023 - f) + (((n + 1) * b) & 63) * f;
    let b1 = (b + 1).min(64);
    // Expected over the two multipliers: 1/64 level × 1023 × 1024.
    let l = at(n, b) as u64 * (1024 - p) as u64 + at(n, b1) as u64 * p as u64;
    // → Deep30 units × 1024: one level = 1023/m Deep30 units.
    (l * k as u64 / (64 * m as u64 * 1024)) as u32
}

/// TMU alpha blend in any depth (6-bit alpha, as the hardware).
pub fn tmu_alpha_d(depth: Depth, src: u32, dst: u32, alpha: u32, additive: bool) -> u32 {
    let s = depth.unpack(src);
    let d = depth.unpack(dst);
    let dk = if additive { 64 } else { 63 - alpha };
    let maxes = depth.max();
    let mut out = [0u32; 3];
    for ch in 0..3 {
        out[ch] = round_half_even((alpha + 1) * s[ch] + dk * d[ch], 6).min(maxes[ch]);
    }
    depth.pack(out)
}

/// Overlay pixel blend in any depth (`setpixel_*` in `line.c`).
pub fn line_pixel_d(depth: Depth, src: u32, dst: u32, alpha: u32, additive: bool) -> u32 {
    let s = depth.unpack(src);
    let d = depth.unpack(dst);
    let maxes = depth.max();
    let mut out = [0u32; 3];
    for ch in 0..3 {
        out[ch] = match (additive, alpha >= 64) {
            (true, true) => (s[ch] + d[ch]).min(maxes[ch]),
            (true, false) => (((s[ch] * alpha) >> 6) + d[ch]).min(maxes[ch]),
            (false, true) => s[ch],
            (false, false) => ((s[ch] * alpha) >> 6) + ((d[ch] * (64 - alpha)) >> 6),
        };
    }
    depth.pack(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn depth_generic_functions_equal_the_565_originals() {
        let d = Depth::Rgb565;
        for &(a, b, c, e) in &[
            (0x1234, 0xffff, 0x0001, 0x8421),
            (0xf800, 0x07e0, 0x001f, 0x0000),
        ] {
            for fx in [0, 13, 32, 63] {
                assert_eq!(
                    bilinear_d(d, a, b, c, e, fx, 40),
                    bilinear(a, b, c, e, fx, 40)
                );
            }
            for al in [0, 31, 63] {
                assert_eq!(tmu_alpha_d(d, a, b, al, false), tmu_alpha(a, b, al, false));
                assert_eq!(tmu_alpha_d(d, a, b, al, true), tmu_alpha(a, b, al, true));
                assert_eq!(line_pixel_d(d, a, b, al, true), line_pixel(a, b, al, true));
            }
            assert_eq!(decay_d(d, a, 50, NO_FLOOR, 7, 9), decay(a, 50));
        }
        assert_eq!(d.from_float(0.3, 0.7, 1.2), float_to_rgb565(0.3, 0.7, 1.2));
    }

    #[test]
    fn deep_decay_is_unbiased() {
        // 0.992 per frame on a mid value: the average over many pixels must
        // be within 0.1 % of the exact product (floor would lose ~0.06 %
        // of full scale per frame regardless of value).
        let d = Depth::Deep30;
        let k = (0.992f64 * 1024.0).round() as u32 - 1;
        let c = d.pack([300, 300, 300]);
        let sum: u64 = (0..20000u32)
            .map(|i| d.unpack(decay_d(d, c, k, NO_FLOOR, i, 77))[0] as u64)
            .sum();
        let mean = sum as f64 / 20000.0;
        let exact = 300.0 * (k + 1) as f64 / 1024.0;
        assert!((mean - exact).abs() < 0.3, "mean {mean} exact {exact}");
        // Full brightness keeps the value.
        assert_eq!(decay_d(d, c, 1023, NO_FLOOR, 5, 5), c);
    }

    #[test]
    fn deep_pack_round_trips() {
        let d = Depth::Deep30;
        assert_eq!(d.unpack(d.pack([1023, 512, 1])), [1023, 512, 1]);
        assert_eq!(d.from_565(0x001f), d.pack([0, 0, 1023]));
        assert_eq!(d.to_rgb8(d.from_rgb8([255, 128, 0])), [255, 128, 0]);
    }

    #[test]
    fn decay_always_loses_a_step() {
        // brightness 62 = factor 63/64: every lit channel drops at least one level.
        assert_eq!(decay(pack(1, 1, 1), 62), 0);
        assert_eq!(decay(pack(31, 63, 31), 62), pack(30, 62, 30));
        assert_eq!(decay(pack(31, 63, 31), 63), pack(31, 63, 31));
    }

    #[test]
    fn bilinear_rounds_half_to_even() {
        // Halfway between 0 and 1 → 0.5 → rounds to even (0).
        let c = bilinear(
            pack(0, 0, 0),
            pack(1, 1, 1),
            pack(0, 0, 0),
            pack(1, 1, 1),
            32,
            0,
        );
        assert_eq!(c, 0);
        // Halfway between 1 and 2 → 1.5 → 2.
        let c = bilinear(
            pack(1, 1, 1),
            pack(2, 2, 2),
            pack(1, 1, 1),
            pack(2, 2, 2),
            32,
            0,
        );
        assert_eq!(c, pack(2, 2, 2));
        // Zero fraction returns the first texel exactly.
        assert_eq!(bilinear(1234, 999, 888, 777, 0, 0), 1234);
    }

    #[test]
    fn alpha_opaque_and_additive() {
        assert_eq!(
            tmu_alpha(pack(10, 20, 30), pack(1, 2, 3), 63, false),
            pack(10, 20, 30)
        );
        assert_eq!(
            tmu_alpha(pack(31, 63, 31), pack(31, 63, 31), 63, true),
            pack(31, 63, 31)
        );
    }
}
