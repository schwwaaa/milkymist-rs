//! Arithmetic for patch evaluation.
//!
//! Milkymist ran patch equations on the PFPU, a small floating-point
//! co-processor that is *not* IEEE-754: it truncates instead of rounding,
//! treats denormals as zero, computes sine from an 8192-step table, and
//! divides using the Quake III inverse-square-root trick. Feedback visuals
//! amplify tiny numeric differences, so to look like the hardware we have to
//! compute like the hardware.
//!
//! [`MathMode::Pfpu`] reproduces the hardware (the default).
//! [`MathMode::Ieee`] uses ordinary `f32` maths, useful for comparison.
//!
//! Registers on the PFPU are untyped 32-bit words. `f2i` produces an integer
//! *bit pattern* that later `i2f`/`isin`/`icos` reinterpret. We keep that by
//! storing every value as an `f32` and using `to_bits`/`from_bits` for the
//! integer views, in both modes.
//!
//! Sources: `milkymist/cores/pfpu/doc/pfpu.tex`, `cores/pfpu/rtl/*.v`,
//! `software/libfpvm/fpvm.c` (how `/`, `sqrt`, `%`, `sin` are lowered).

/// Which arithmetic to use when evaluating patches.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum MathMode {
    /// Bit-faithful-as-practical emulation of the Milkymist PFPU.
    #[default]
    Pfpu,
    /// Plain IEEE-754 `f32` maths.
    Ieee,
}

/// Radians → 1/8192 turn, exactly as the compiler stores it
/// (`FPVM_TRIG_CONV` in `software/include/fpvm/is.h`, rounded to `f32`).
// The original used this truncated pi; keep it so angles quantise identically.
#[allow(clippy::approx_constant)]
pub const TRIG_CONV: f32 = (8192.0f64 / (2.0 * 3.14159265358)) as f32;

/// Quarter-wave sine table burned into the PFPU (`cores/pfpu/roms/sin.rom`):
/// entry `i` holds `sinf(PI * i / 4096)` as raw IEEE bits, without sign bit.
static SIN_ROM_HEX: &str = include_str!("sin.rom");

fn sin_rom() -> &'static [u32; 2048] {
    use std::sync::OnceLock;
    static ROM: OnceLock<[u32; 2048]> = OnceLock::new();
    ROM.get_or_init(|| {
        let mut rom = [0u32; 2048];
        for (i, line) in SIN_ROM_HEX.lines().enumerate().take(2048) {
            rom[i] = u32::from_str_radix(line.trim(), 16).expect("sin.rom is hex");
        }
        rom
    })
}

/// PFPU treats any number with a zero exponent as zero.
#[inline]
fn flush(x: f32) -> f32 {
    if x.to_bits() & 0x7f80_0000 == 0 {
        0.0
    } else {
        x
    }
}

/// Convert an exact `f64` result to `f32` rounding toward zero (the PFPU
/// truncates mantissas instead of rounding them).
#[inline]
fn round_toward_zero(x: f64) -> f32 {
    let r = x as f32; // round-to-nearest
    if r != 0.0 && r.is_finite() && (r as f64).abs() > x.abs() {
        // Step one ULP toward zero. Decrementing the magnitude bits works for
        // both signs because the sign lives in the top bit.
        f32::from_bits(r.to_bits() - 1)
    } else {
        r
    }
}

/// The PFPU `SIN`/`COS` unit: input is an integer angle in 1/8192 turns.
/// Mirrors `cores/pfpu/rtl/pfpu_sincos.v` stage by stage.
pub fn pfpu_sincos(a: i32, cos: bool) -> f32 {
    let a = a as u32;
    // Stage 1: fold negative inputs.
    let s1 = if a & 0x8000_0000 != 0 {
        let neg = 0u32.wrapping_sub(a) & 0x1fff;
        if cos {
            neg
        } else {
            (neg + 4096) & 0x1fff
        }
    } else {
        a & 0x1fff
    };
    // Stage 2: quadrant → sign and ROM address.
    let low = s1 & 0x7ff;
    let bit11 = s1 & 0x800 != 0;
    let bit12 = s1 & 0x1000 != 0;
    let (sign, rom_a, is_one) = if cos {
        let sign = bit12 ^ bit11;
        if bit11 {
            (sign, low, false)
        } else {
            (sign, 0u32.wrapping_sub(low) & 0x7ff, low == 0)
        }
    } else if bit11 {
        (bit12, 0u32.wrapping_sub(low) & 0x7ff, low == 0)
    } else {
        (bit12, low, false)
    };
    // Stage 3: ROM lookup.
    let magnitude = if is_one {
        0x3f80_0000
    } else {
        sin_rom()[rom_a as usize]
    };
    f32::from_bits(((sign as u32) << 31) | magnitude)
}

/// `QUAKE` instruction: `0x5f3759df - ((A & 0x7fffffff) >> 1)`.
#[inline]
pub fn quake(a: f32) -> f32 {
    f32::from_bits(0x5f37_59df_u32.wrapping_sub((a.to_bits() & 0x7fff_ffff) >> 1))
}

/// Integer view of a register (the result of `f2i`).
#[inline]
pub fn as_int(v: f32) -> i32 {
    v.to_bits() as i32
}

/// Store an integer bit pattern in a register.
#[inline]
pub fn from_int(i: i32) -> f32 {
    f32::from_bits(i as u32)
}

impl MathMode {
    pub fn add(self, a: f32, b: f32) -> f32 {
        match self {
            MathMode::Ieee => a + b,
            MathMode::Pfpu => flush(round_toward_zero(flush(a) as f64 + flush(b) as f64)),
        }
    }

    pub fn sub(self, a: f32, b: f32) -> f32 {
        match self {
            MathMode::Ieee => a - b,
            MathMode::Pfpu => flush(round_toward_zero(flush(a) as f64 - flush(b) as f64)),
        }
    }

    pub fn mul(self, a: f32, b: f32) -> f32 {
        match self {
            MathMode::Ieee => a * b,
            // pfpu_fmul.v: 24x24-bit mantissa product, truncated; zero if
            // either input has a zero exponent.
            MathMode::Pfpu => flush(round_toward_zero(flush(a) as f64 * flush(b) as f64)),
        }
    }

    pub fn abs(self, a: f32) -> f32 {
        f32::from_bits(a.to_bits() & 0x7fff_ffff)
    }

    /// `TSIGN`: result takes magnitude of `a`, sign `a.sign XOR b.sign`.
    pub fn tsign(self, a: f32, b: f32) -> f32 {
        let sign = (a.to_bits() ^ b.to_bits()) & 0x8000_0000;
        f32::from_bits(sign | (a.to_bits() & 0x7fff_ffff))
    }

    /// `f2i`: truncate toward zero, keep the integer as a bit pattern.
    pub fn f2i(self, a: f32) -> f32 {
        let a = if self == MathMode::Pfpu { flush(a) } else { a };
        from_int(a as i32)
    }

    /// `i2f`: reinterpret the register as an integer and convert.
    pub fn i2f(self, a: f32) -> f32 {
        let i = as_int(a);
        match self {
            MathMode::Ieee => i as f32,
            MathMode::Pfpu => round_toward_zero(i as f64),
        }
    }

    /// `int(x)` is compiled as `i2f(f2i(x))`.
    pub fn int(self, a: f32) -> f32 {
        self.i2f(self.f2i(a))
    }

    pub fn quake(self, a: f32) -> f32 {
        quake(a)
    }

    /// `invsqrt`: Quake seed + two Newton steps (`add_inv_sqrt` in fpvm.c).
    pub fn invsqrt(self, x: f32) -> f32 {
        match self {
            MathMode::Ieee => 1.0 / x.sqrt(),
            MathMode::Pfpu => {
                let step = |y: f32| {
                    let yy = self.mul(y, y);
                    let hx = self.mul(0.5, x);
                    let hxyy = self.mul(hx, yy);
                    let sub = self.sub(1.5, hxyy);
                    self.mul(sub, y)
                };
                step(step(quake(x)))
            }
        }
    }

    pub fn sqrt(self, x: f32) -> f32 {
        match self {
            MathMode::Ieee => x.sqrt(),
            MathMode::Pfpu => self.mul(x, self.invsqrt(x)),
        }
    }

    /// `a/b` = `tsign(a,b) * invsqrt(|b|)^2` on the PFPU.
    pub fn div(self, a: f32, b: f32) -> f32 {
        match self {
            MathMode::Ieee => a / b,
            MathMode::Pfpu => {
                let a2 = self.tsign(a, b);
                let b2 = self.abs(b);
                let inv = self.invsqrt(b2);
                let inv2 = self.mul(inv, inv);
                self.mul(inv2, a2)
            }
        }
    }

    /// `a % b` as lowered by fpvm.c (note: no sign handling of `b`).
    pub fn percent(self, a: f32, b: f32) -> f32 {
        match self {
            MathMode::Ieee => a - b * ((a / b) as i32 as f32),
            MathMode::Pfpu => {
                let inv = self.invsqrt(b);
                let inv2 = self.mul(inv, inv);
                let quotient = self.mul(inv2, a);
                let iq = self.int(quotient);
                let bq = self.mul(b, iq);
                self.sub(a, bq)
            }
        }
    }

    pub fn sqr(self, a: f32) -> f32 {
        self.mul(a, a)
    }

    pub fn sin(self, x: f32) -> f32 {
        match self {
            MathMode::Ieee => x.sin(),
            MathMode::Pfpu => self.isin(self.f2i(self.mul(TRIG_CONV, x))),
        }
    }

    pub fn cos(self, x: f32) -> f32 {
        match self {
            MathMode::Ieee => x.cos(),
            MathMode::Pfpu => self.icos(self.f2i(self.mul(TRIG_CONV, x))),
        }
    }

    /// `isin`: integer angle in 1/8192 turns (both modes use the table, since
    /// this function only exists because of the hardware).
    pub fn isin(self, a: f32) -> f32 {
        pfpu_sincos(as_int(a), false)
    }

    pub fn icos(self, a: f32) -> f32 {
        pfpu_sincos(as_int(a), true)
    }

    /// `ABOVE`: 1.0 if a > b. The PFPU compares sign+magnitude bitwise.
    pub fn above(self, a: f32, b: f32) -> f32 {
        let r = match self {
            MathMode::Ieee => a > b,
            MathMode::Pfpu => {
                let (ab, bb) = (a.to_bits(), b.to_bits());
                let (am, bm) = (ab & 0x7fff_ffff, bb & 0x7fff_ffff);
                match (ab >> 31, bb >> 31) {
                    (0, 0) => am > bm,
                    (0, 1) => true,
                    (1, 0) => false,
                    _ => am < bm,
                }
            }
        };
        if r {
            1.0
        } else {
            0.0
        }
    }

    pub fn below(self, a: f32, b: f32) -> f32 {
        self.above(b, a)
    }

    /// `EQUAL`: bitwise equality on the PFPU.
    pub fn equal(self, a: f32, b: f32) -> f32 {
        let r = match self {
            MathMode::Ieee => a == b,
            MathMode::Pfpu => a.to_bits() == b.to_bits(),
        };
        if r {
            1.0
        } else {
            0.0
        }
    }

    /// Truth test used by `IF`: the PFPU checks "register != 0" bitwise.
    pub fn truthy(self, c: f32) -> bool {
        match self {
            MathMode::Ieee => c != 0.0,
            MathMode::Pfpu => c.to_bits() != 0,
        }
    }

    pub fn select(self, c: f32, a: f32, b: f32) -> f32 {
        if self.truthy(c) {
            a
        } else {
            b
        }
    }

    pub fn min(self, a: f32, b: f32) -> f32 {
        // ABOVE(a,b) → IF(b, a)
        let c = self.above(a, b);
        self.select(c, b, a)
    }

    pub fn max(self, a: f32, b: f32) -> f32 {
        let c = self.above(a, b);
        self.select(c, a, b)
    }

    pub fn bnot(self, a: f32) -> f32 {
        self.equal(a, 0.0)
    }

    pub fn band(self, a: f32, b: f32) -> f32 {
        let t = self.select(a, 1.0, 0.0);
        self.select(b, t, 0.0)
    }

    pub fn bor(self, a: f32, b: f32) -> f32 {
        let t = self.select(a, 1.0, 0.0);
        self.select(b, 1.0, t)
    }

    /// Negation is `TSIGN(a, -const)`, i.e. a sign flip.
    pub fn negate(self, a: f32) -> f32 {
        f32::from_bits(a.to_bits() ^ 0x8000_0000)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sincos_matches_libm_closely() {
        for i in -20000..20000 {
            let angle = i as f64 * std::f64::consts::TAU / 8192.0;
            let s = pfpu_sincos(i, false) as f64;
            let c = pfpu_sincos(i, true) as f64;
            assert!(
                (s - angle.sin()).abs() < 1e-6,
                "sin {i}: {s} vs {}",
                angle.sin()
            );
            assert!(
                (c - angle.cos()).abs() < 1e-6,
                "cos {i}: {c} vs {}",
                angle.cos()
            );
        }
    }

    #[test]
    fn quake_constant() {
        // 1.0 = 0x3f800000 → 0x5f3759df - 0x1fc00000 = 0x3f7759df ≈ 0.966
        assert_eq!(quake(1.0).to_bits(), 0x3f77_59df);
    }

    #[test]
    fn pfpu_division_is_close_but_not_exact() {
        let m = MathMode::Pfpu;
        let q = m.div(1.0, 1.031);
        assert!((q - 1.0 / 1.031).abs() < 1e-5);
        assert_eq!(m.div(-6.0, 3.0).signum(), -1.0);
    }

    #[test]
    fn rounding_toward_zero() {
        let x = 1.0f64 + 2f64.powi(-24) * 1.5; // nearest would round up
        assert_eq!(round_toward_zero(x), 1.0);
        assert_eq!(round_toward_zero(-x), -1.0);
    }

    #[test]
    fn pfpu_compare_semantics() {
        let m = MathMode::Pfpu;
        assert_eq!(m.above(0.0, -0.0), 1.0); // sign-magnitude quirk
        assert_eq!(m.above(-1.0, -2.0), 1.0);
        assert_eq!(m.equal(0.0, -0.0), 0.0); // bitwise
        assert!(m.truthy(-0.0));
    }
}
