//! Built-in ("system") variables of the patch language.
//!
//! Mirrors `flickernoise/src/compiler/fnp.ids` (names, aliases, which
//! variables also exist per-vertex) and `load_defaults()` in `compiler.c`
//! (initial values).
//!
//! Two lifetimes matter:
//! * Built-ins are reset to their initial value at the start of **every**
//!   frame (`reinit_all_pfv` in `eval.c`).
//! * User variables keep their value from frame to frame.

/// A per-frame built-in variable. The discriminant is its index in
/// [`Pfv::ALL`] and in per-frame state arrays.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
#[repr(u8)]
#[allow(missing_docs)]
pub enum Pfv {
    Sx,
    Sy,
    Cx,
    Cy,
    Rot,
    Dx,
    Dy,
    Zoom,
    Decay,
    WaveMode,
    WaveScale,
    WaveAdditive,
    WaveUsedots,
    WaveBrighten,
    WaveThick,
    WaveX,
    WaveY,
    WaveR,
    WaveG,
    WaveB,
    WaveA,
    ObSize,
    ObR,
    ObG,
    ObB,
    ObA,
    IbSize,
    IbR,
    IbG,
    IbB,
    IbA,
    MvX,
    MvY,
    MvDx,
    MvDy,
    MvL,
    MvR,
    MvG,
    MvB,
    MvA,
    TexWrap,
    Time,
    Frame,
    Bass,
    Mid,
    Treb,
    BassAtt,
    MidAtt,
    TrebAtt,
    Warp,
    WarpAnimSpeed,
    WarpScale,
    Q1,
    Q2,
    Q3,
    Q4,
    Q5,
    Q6,
    Q7,
    Q8,
    VideoEchoAlpha,
    VideoEchoZoom,
    VideoEchoOrientation,
    Dmx1,
    Dmx2,
    Dmx3,
    Dmx4,
    Dmx5,
    Dmx6,
    Dmx7,
    Dmx8,
    Idmx1,
    Idmx2,
    Idmx3,
    Idmx4,
    Idmx5,
    Idmx6,
    Idmx7,
    Idmx8,
    Osc1,
    Osc2,
    Osc3,
    Osc4,
    VideoA,
    Image1A,
    Image1X,
    Image1Y,
    Image1Zoom,
    Image1Index,
    Image2A,
    Image2X,
    Image2Y,
    Image2Zoom,
    Image2Index,
}

/// Number of per-frame built-ins.
pub const PFV_COUNT: usize = Pfv::Image2Index as usize + 1;

impl Pfv {
    /// Every built-in, in index order.
    pub const ALL: [Pfv; PFV_COUNT] = {
        use Pfv::*;
        [
            Sx,
            Sy,
            Cx,
            Cy,
            Rot,
            Dx,
            Dy,
            Zoom,
            Decay,
            WaveMode,
            WaveScale,
            WaveAdditive,
            WaveUsedots,
            WaveBrighten,
            WaveThick,
            WaveX,
            WaveY,
            WaveR,
            WaveG,
            WaveB,
            WaveA,
            ObSize,
            ObR,
            ObG,
            ObB,
            ObA,
            IbSize,
            IbR,
            IbG,
            IbB,
            IbA,
            MvX,
            MvY,
            MvDx,
            MvDy,
            MvL,
            MvR,
            MvG,
            MvB,
            MvA,
            TexWrap,
            Time,
            Frame,
            Bass,
            Mid,
            Treb,
            BassAtt,
            MidAtt,
            TrebAtt,
            Warp,
            WarpAnimSpeed,
            WarpScale,
            Q1,
            Q2,
            Q3,
            Q4,
            Q5,
            Q6,
            Q7,
            Q8,
            VideoEchoAlpha,
            VideoEchoZoom,
            VideoEchoOrientation,
            Dmx1,
            Dmx2,
            Dmx3,
            Dmx4,
            Dmx5,
            Dmx6,
            Dmx7,
            Dmx8,
            Idmx1,
            Idmx2,
            Idmx3,
            Idmx4,
            Idmx5,
            Idmx6,
            Idmx7,
            Idmx8,
            Osc1,
            Osc2,
            Osc3,
            Osc4,
            VideoA,
            Image1A,
            Image1X,
            Image1Y,
            Image1Zoom,
            Image1Index,
            Image2A,
            Image2X,
            Image2Y,
            Image2Zoom,
            Image2Index,
        ]
    };

    /// Index into per-frame state arrays.
    pub fn index(self) -> usize {
        self as usize
    }

    /// Canonical name, as listed first in `fnp.ids`.
    pub fn name(self) -> &'static str {
        use Pfv::*;
        match self {
            Sx => "sx",
            Sy => "sy",
            Cx => "cx",
            Cy => "cy",
            Rot => "rot",
            Dx => "dx",
            Dy => "dy",
            Zoom => "zoom",
            Decay => "decay",
            WaveMode => "wave_mode",
            WaveScale => "wave_scale",
            WaveAdditive => "wave_additive",
            WaveUsedots => "wave_usedots",
            WaveBrighten => "wave_brighten",
            WaveThick => "wave_thick",
            WaveX => "wave_x",
            WaveY => "wave_y",
            WaveR => "wave_r",
            WaveG => "wave_g",
            WaveB => "wave_b",
            WaveA => "wave_a",
            ObSize => "ob_size",
            ObR => "ob_r",
            ObG => "ob_g",
            ObB => "ob_b",
            ObA => "ob_a",
            IbSize => "ib_size",
            IbR => "ib_r",
            IbG => "ib_g",
            IbB => "ib_b",
            IbA => "ib_a",
            MvX => "nMotionVectorsX",
            MvY => "nMotionVectorsY",
            MvDx => "mv_dx",
            MvDy => "mv_dy",
            MvL => "mv_l",
            MvR => "mv_r",
            MvG => "mv_g",
            MvB => "mv_b",
            MvA => "mv_a",
            TexWrap => "bTexWrap",
            Time => "time",
            Frame => "frame",
            Bass => "bass",
            Mid => "mid",
            Treb => "treb",
            BassAtt => "bass_att",
            MidAtt => "mid_att",
            TrebAtt => "treb_att",
            Warp => "warp",
            WarpAnimSpeed => "fWarpAnimSpeed",
            WarpScale => "fWarpScale",
            Q1 => "q1",
            Q2 => "q2",
            Q3 => "q3",
            Q4 => "q4",
            Q5 => "q5",
            Q6 => "q6",
            Q7 => "q7",
            Q8 => "q8",
            VideoEchoAlpha => "fVideoEchoAlpha",
            VideoEchoZoom => "fVideoEchoZoom",
            VideoEchoOrientation => "nVideoEchoOrientation",
            Dmx1 => "dmx1",
            Dmx2 => "dmx2",
            Dmx3 => "dmx3",
            Dmx4 => "dmx4",
            Dmx5 => "dmx5",
            Dmx6 => "dmx6",
            Dmx7 => "dmx7",
            Dmx8 => "dmx8",
            Idmx1 => "idmx1",
            Idmx2 => "idmx2",
            Idmx3 => "idmx3",
            Idmx4 => "idmx4",
            Idmx5 => "idmx5",
            Idmx6 => "idmx6",
            Idmx7 => "idmx7",
            Idmx8 => "idmx8",
            Osc1 => "osc1",
            Osc2 => "osc2",
            Osc3 => "osc3",
            Osc4 => "osc4",
            VideoA => "video_a",
            Image1A => "image1_a",
            Image1X => "image1_x",
            Image1Y => "image1_y",
            Image1Zoom => "image1_zoom",
            Image1Index => "image1_index",
            Image2A => "image2_a",
            Image2X => "image2_x",
            Image2Y => "image2_y",
            Image2Zoom => "image2_zoom",
            Image2Index => "image2_index",
        }
    }

    /// Alternative names (MilkDrop spellings) from the "Aliases" block of
    /// `fnp.ids`.
    pub fn aliases(self) -> &'static [&'static str] {
        use Pfv::*;
        match self {
            Decay => &["fDecay"],
            WaveMode => &["nWaveMode"],
            WaveScale => &["fWaveScale"],
            WaveAdditive => &["bAdditiveWaves"],
            WaveUsedots => &["bWaveDots"],
            WaveBrighten => &["bMaximizeWaveColor"],
            WaveThick => &["bWaveThick"],
            WaveA => &["fWaveAlpha"],
            _ => &[],
        }
    }

    /// True if the variable also exists in per-vertex code and is copied
    /// there each frame (`transfer_pvv_regs` in `eval.c`).
    pub fn is_per_vertex(self) -> bool {
        use Pfv::*;
        matches!(
            self,
            Sx | Sy
                | Cx
                | Cy
                | Rot
                | Dx
                | Dy
                | Zoom
                | Time
                | Frame
                | Bass
                | Mid
                | Treb
                | BassAtt
                | MidAtt
                | TrebAtt
                | Warp
                | WarpAnimSpeed
                | WarpScale
                | Q1
                | Q2
                | Q3
                | Q4
                | Q5
                | Q6
                | Q7
                | Q8
                | Idmx1
                | Idmx2
                | Idmx3
                | Idmx4
                | Idmx5
                | Idmx6
                | Idmx7
                | Idmx8
                | Osc1
                | Osc2
                | Osc3
                | Osc4
        )
    }

    /// "Live" inputs that the engine writes every frame (`SF_LIVE`). They
    /// cannot be bound to MIDI controls.
    pub fn is_live(self) -> bool {
        use Pfv::*;
        matches!(
            self,
            Time | Frame
                | Bass
                | Mid
                | Treb
                | BassAtt
                | MidAtt
                | TrebAtt
                | Idmx1
                | Idmx2
                | Idmx3
                | Idmx4
                | Idmx5
                | Idmx6
                | Idmx7
                | Idmx8
                | Osc1
                | Osc2
                | Osc3
                | Osc4
        )
    }

    /// Default initial value (`load_defaults()` in `compiler.c`).
    pub fn default_value(self) -> f32 {
        use Pfv::*;
        match self {
            Sx | Sy | Zoom | Decay | WaveMode | WaveScale => 1.0,
            WaveR | WaveG | WaveB | WaveA => 1.0,
            Cx | Cy | WaveX | WaveY => 0.5,
            MvX => 16.0,
            MvY => 12.0,
            MvDx | MvDy => 0.02,
            MvL => 1.0,
            WarpScale => 1.0,
            VideoEchoZoom => 1.0,
            Image1X | Image1Y | Image2X | Image2Y => 0.5,
            Image1Zoom | Image2Zoom => 1.0,
            Image2Index => 1.0,
            _ => 0.0,
        }
    }

    /// Look up a built-in by canonical name or alias. Names are case-sensitive.
    pub fn from_name(name: &str) -> Option<Pfv> {
        Pfv::ALL
            .iter()
            .copied()
            .find(|p| p.name() == name || p.aliases().contains(&name))
    }
}

/// Fresh array of default initial values.
pub fn default_initials() -> [f32; PFV_COUNT] {
    let mut v = [0.0; PFV_COUNT];
    for p in Pfv::ALL {
        v[p.index()] = p.default_value();
    }
    v
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn all_is_in_index_order() {
        for (i, p) in Pfv::ALL.iter().enumerate() {
            assert_eq!(p.index(), i, "{p:?}");
        }
    }

    #[test]
    fn aliases_resolve() {
        assert_eq!(Pfv::from_name("fDecay"), Some(Pfv::Decay));
        assert_eq!(Pfv::from_name("bTexWrap"), Some(Pfv::TexWrap));
        assert_eq!(Pfv::from_name("tex_wrap"), None); // not in fnp.ids
        assert_eq!(Pfv::from_name("fWaveAlpha"), Some(Pfv::WaveA));
    }
}
