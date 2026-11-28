//! Preset parameters: every built-in variable of every preset, reachable by
//! MIDI and OSC.
//!
//! A Flickernoise preset is a set of built-in variables (`zoom`, `decay`,
//! `wave_r`, `ob_size`, …) given starting values at the top of the file,
//! plus equations that change some of them every frame. This module makes
//! **all 74 settable built-ins** controllable, on every preset, at fixed
//! numbers that are the same for every preset:
//!
//! * MIDI: channel 16 (configurable), CC *n* = parameter *n* (1–74).
//! * OSC: `/param/<name>` with 0.0–1.0 across the parameter's range.
//!
//! ## What a knob does to a parameter
//!
//! Each frame the engine resets every built-in to its starting value, then
//! runs the preset's per-frame equations. So for each parameter of each
//! preset there are two cases, decided when the preset loads:
//!
//! * **Starting value** — the preset never assigns the parameter in its
//!   equations, or only adjusts it relative to itself (`zoom = zoom +
//!   0.02*bass`). The knob changes the starting value; the preset's own
//!   motion continues on top.
//! * **Override** — the preset overwrites it outright (`zoom = 1 +
//!   0.03*bass`), which would make a starting value pointless. The knob
//!   replaces the equation's result, so it always has a visible effect.
//!
//! Parameters are untouched until you move them, and return to the preset's
//! own values when the preset changes or on reset.

use fnp::parser::{Expr, Patch};
use fnp::{FrameValues, Pfv, Program};
use serde::Serialize;

/// One settable built-in: (variable, description, min, max, whole numbers).
pub struct ParamDef {
    pub pfv: Pfv,
    pub help: &'static str,
    pub min: f32,
    pub max: f32,
    pub integer: bool,
}

const fn p(pfv: Pfv, help: &'static str, min: f32, max: f32, integer: bool) -> ParamDef {
    ParamDef {
        pfv,
        help,
        min,
        max,
        integer,
    }
}

/// The parameter table. Its order defines the MIDI CC numbers (1-based) and
/// must never change once released; append new entries at the end.
pub const PARAMS: &[ParamDef] = &[
    p(
        Pfv::Sx,
        "horizontal stretch of the feedback each frame",
        0.8,
        1.2,
        false,
    ),
    p(
        Pfv::Sy,
        "vertical stretch of the feedback each frame",
        0.8,
        1.2,
        false,
    ),
    p(
        Pfv::Cx,
        "horizontal centre of zoom/rotation/stretch",
        0.0,
        1.0,
        false,
    ),
    p(
        Pfv::Cy,
        "vertical centre of zoom/rotation/stretch",
        0.0,
        1.0,
        false,
    ),
    p(
        Pfv::Rot,
        "rotation of the feedback each frame (radians)",
        -0.2,
        0.2,
        false,
    ),
    p(
        Pfv::Dx,
        "sideways drift of the feedback each frame",
        -0.05,
        0.05,
        false,
    ),
    p(
        Pfv::Dy,
        "vertical drift of the feedback each frame",
        -0.05,
        0.05,
        false,
    ),
    p(
        Pfv::Zoom,
        "zoom of the feedback each frame (>1 = in)",
        0.8,
        1.2,
        false,
    ),
    p(
        Pfv::Decay,
        "how much of the previous frame survives (trail length)",
        0.0,
        1.0,
        false,
    ),
    p(Pfv::WaveMode, "waveform shape (0–7)", 0.0, 7.0, true),
    p(Pfv::WaveScale, "waveform size", 0.0, 10.0, false),
    p(
        Pfv::WaveAdditive,
        "waveform added instead of blended (0/1)",
        0.0,
        1.0,
        true,
    ),
    p(
        Pfv::WaveUsedots,
        "waveform drawn as dots (0/1)",
        0.0,
        1.0,
        true,
    ),
    p(
        Pfv::WaveBrighten,
        "waveform colour maximised (0/1)",
        0.0,
        1.0,
        true,
    ),
    p(Pfv::WaveThick, "thick waveform lines (0/1)", 0.0, 1.0, true),
    p(Pfv::WaveX, "waveform horizontal position", 0.0, 1.0, false),
    p(Pfv::WaveY, "waveform vertical position", 0.0, 1.0, false),
    p(Pfv::WaveR, "waveform red", 0.0, 1.0, false),
    p(Pfv::WaveG, "waveform green", 0.0, 1.0, false),
    p(Pfv::WaveB, "waveform blue", 0.0, 1.0, false),
    p(Pfv::WaveA, "waveform opacity", 0.0, 1.0, false),
    p(Pfv::ObSize, "outer border thickness", 0.0, 0.2, false),
    p(Pfv::ObR, "outer border red", 0.0, 1.0, false),
    p(Pfv::ObG, "outer border green", 0.0, 1.0, false),
    p(Pfv::ObB, "outer border blue", 0.0, 1.0, false),
    p(Pfv::ObA, "outer border opacity", 0.0, 1.0, false),
    p(Pfv::IbSize, "inner border thickness", 0.0, 0.2, false),
    p(Pfv::IbR, "inner border red", 0.0, 1.0, false),
    p(Pfv::IbG, "inner border green", 0.0, 1.0, false),
    p(Pfv::IbB, "inner border blue", 0.0, 1.0, false),
    p(Pfv::IbA, "inner border opacity", 0.0, 1.0, false),
    p(Pfv::MvX, "motion-vector grid columns", 0.0, 64.0, true),
    p(Pfv::MvY, "motion-vector grid rows", 0.0, 48.0, true),
    p(
        Pfv::MvDx,
        "motion-vector grid horizontal offset",
        -0.1,
        0.1,
        false,
    ),
    p(
        Pfv::MvDy,
        "motion-vector grid vertical offset",
        -0.1,
        0.1,
        false,
    ),
    p(Pfv::MvL, "motion-vector length", 0.0, 5.0, false),
    p(Pfv::MvR, "motion-vector red", 0.0, 1.0, false),
    p(Pfv::MvG, "motion-vector green", 0.0, 1.0, false),
    p(Pfv::MvB, "motion-vector blue", 0.0, 1.0, false),
    p(Pfv::MvA, "motion-vector opacity", 0.0, 1.0, false),
    p(
        Pfv::TexWrap,
        "feedback wraps around the edges (0/1)",
        0.0,
        1.0,
        true,
    ),
    p(
        Pfv::Warp,
        "amount of the built-in wobbly warp",
        0.0,
        3.0,
        false,
    ),
    p(
        Pfv::WarpAnimSpeed,
        "speed of the warp's motion",
        0.0,
        5.0,
        false,
    ),
    p(
        Pfv::WarpScale,
        "size of the warp's ripples",
        0.1,
        5.0,
        false,
    ),
    p(
        Pfv::Q1,
        "q1: value handed from per-frame to per-vertex code (preset-specific)",
        -2.0,
        2.0,
        false,
    ),
    p(Pfv::Q2, "q2: preset-specific", -2.0, 2.0, false),
    p(Pfv::Q3, "q3: preset-specific", -2.0, 2.0, false),
    p(Pfv::Q4, "q4: preset-specific", -2.0, 2.0, false),
    p(Pfv::Q5, "q5: preset-specific", -2.0, 2.0, false),
    p(Pfv::Q6, "q6: preset-specific", -2.0, 2.0, false),
    p(Pfv::Q7, "q7: preset-specific", -2.0, 2.0, false),
    p(Pfv::Q8, "q8: preset-specific", -2.0, 2.0, false),
    p(
        Pfv::VideoEchoAlpha,
        "echo: opacity of a zoomed second copy",
        0.0,
        1.0,
        false,
    ),
    p(
        Pfv::VideoEchoZoom,
        "echo: zoom of the second copy",
        0.5,
        2.0,
        false,
    ),
    p(
        Pfv::VideoEchoOrientation,
        "echo: flip of the second copy (0–3)",
        0.0,
        3.0,
        true,
    ),
    p(Pfv::Dmx1, "DMX output 1 (Art-Net)", 0.0, 1.0, false),
    p(Pfv::Dmx2, "DMX output 2", 0.0, 1.0, false),
    p(Pfv::Dmx3, "DMX output 3", 0.0, 1.0, false),
    p(Pfv::Dmx4, "DMX output 4", 0.0, 1.0, false),
    p(Pfv::Dmx5, "DMX output 5", 0.0, 1.0, false),
    p(Pfv::Dmx6, "DMX output 6", 0.0, 1.0, false),
    p(Pfv::Dmx7, "DMX output 7", 0.0, 1.0, false),
    p(Pfv::Dmx8, "DMX output 8", 0.0, 1.0, false),
    p(
        Pfv::VideoA,
        "camera layer opacity (added every frame)",
        0.0,
        1.0,
        false,
    ),
    p(Pfv::Image1A, "image 1 opacity", 0.0, 1.0, false),
    p(Pfv::Image1X, "image 1 horizontal position", 0.0, 1.0, false),
    p(Pfv::Image1Y, "image 1 vertical position", 0.0, 1.0, false),
    p(Pfv::Image1Zoom, "image 1 size", 0.0, 2.0, false),
    p(Pfv::Image1Index, "image 1: which picture", 0.0, 8.0, true),
    p(Pfv::Image2A, "image 2 opacity", 0.0, 1.0, false),
    p(Pfv::Image2X, "image 2 horizontal position", 0.0, 1.0, false),
    p(Pfv::Image2Y, "image 2 vertical position", 0.0, 1.0, false),
    p(Pfv::Image2Zoom, "image 2 size", 0.0, 2.0, false),
    p(Pfv::Image2Index, "image 2: which picture", 0.0, 8.0, true),
];

/// Default MIDI channel for parameters.
pub const DEFAULT_PARAM_CHANNEL: u8 = 16;

/// OSC address of a parameter.
pub fn osc_address(p: Pfv) -> String {
    format!("/param/{}", p.name())
}

/// Index in [`PARAMS`] by variable name (canonical or alias).
pub fn find(name: &str) -> Option<usize> {
    let pfv = Pfv::from_name(name)?;
    PARAMS.iter().position(|d| d.pfv == pfv)
}

/// How a knob acts on one parameter of one preset (see module docs).
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "camelCase")]
pub enum Mode {
    /// Sets the starting value; the preset's equations still run on it.
    Start,
    /// Replaces the preset's equation result.
    Override,
}

/// What one preset does with one parameter.
#[derive(Clone, Debug)]
pub struct ParamInfo {
    pub mode: Mode,
    /// Set at the top of the preset file.
    pub written: bool,
    /// Assigned in per-frame equations.
    pub computed: bool,
    /// Also assigned in per-vertex equations (varies across the image).
    pub per_vertex: bool,
}

fn reads(e: &Expr, target: &dyn Fn(usize) -> bool) -> bool {
    match e {
        Expr::Const(_) => false,
        Expr::Var(id) => target(*id),
        Expr::Unary(_, a) => reads(a, target),
        Expr::Binary(_, a, b) => reads(a, target) || reads(b, target),
        Expr::If(a, b, c) => reads(a, target) || reads(b, target) || reads(c, target),
    }
}

/// Analyse a preset: one [`ParamInfo`] per entry of [`PARAMS`].
pub fn analyze(patch: &Patch) -> Vec<ParamInfo> {
    PARAMS
        .iter()
        .map(|d| {
            let is_p = |id: usize| patch.symbols[id].builtin == Some(d.pfv);
            let assigns: Vec<_> = patch.per_frame.iter().filter(|a| is_p(a.target)).collect();
            // The first assignment decides: if it builds on the old value the
            // starting value still matters; if not, the equation owns it.
            let overwritten = assigns.first().is_some_and(|a| !reads(&a.value, &is_p));
            ParamInfo {
                mode: if overwritten {
                    Mode::Override
                } else {
                    Mode::Start
                },
                written: patch.initial_set.contains(&d.pfv),
                computed: !assigns.is_empty(),
                per_vertex: patch.per_vertex.iter().any(|a| is_p(a.target)),
            }
        })
        .collect()
}

/// Knob position 0–1 → parameter value.
pub fn value_at(i: usize, knob: f32) -> f32 {
    let d = &PARAMS[i];
    let v = d.min + knob.clamp(0.0, 1.0) * (d.max - d.min);
    if d.integer {
        v.round()
    } else {
        v
    }
}

/// Parameter value → knob position 0–1 (for display).
pub fn knob_of(i: usize, value: f32) -> f32 {
    let d = &PARAMS[i];
    ((value - d.min) / (d.max - d.min)).clamp(0.0, 1.0)
}

/// Knob settings of one loaded preset.
#[derive(Clone, Debug)]
pub struct PresetParams {
    pub info: Vec<ParamInfo>,
    /// Value set by a knob, per parameter; `None` = the preset's own.
    pub set: Vec<Option<f32>>,
}

impl PresetParams {
    pub fn new(patch: &Patch) -> Self {
        PresetParams {
            info: analyze(patch),
            set: vec![None; PARAMS.len()],
        }
    }

    /// Set parameter `i` to knob position 0–1. Returns the value.
    pub fn set_knob(&mut self, i: usize, knob: f32, program: &mut Program) -> f32 {
        let v = value_at(i, knob);
        self.set[i] = Some(v);
        if self.info[i].mode == Mode::Start {
            program.set_base(PARAMS[i].pfv, v);
        }
        v
    }

    /// Back to the preset's own values.
    pub fn reset(&mut self, program: &mut Program) {
        for (i, s) in self.set.iter_mut().enumerate() {
            if s.take().is_some() {
                program.reset_base(PARAMS[i].pfv);
            }
        }
    }

    /// After the per-frame equations: apply overrides.
    pub fn apply(&self, values: &mut FrameValues) {
        for (i, s) in self.set.iter().enumerate() {
            if let (Some(v), Mode::Override) = (s, self.info[i].mode) {
                values.values[PARAMS[i].pfv.index()] = *v;
            }
        }
    }
}

/// One row for the UI.
#[derive(Clone, Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct ParamRow {
    /// 1-based: the MIDI CC number on the parameter channel.
    pub number: usize,
    pub name: String,
    pub osc: String,
    pub help: String,
    pub min: f32,
    pub max: f32,
    /// What the preset file says (its starting value).
    pub written_value: f32,
    /// Value this frame, after equations and knobs.
    pub value: f32,
    pub mode: Mode,
    pub written: bool,
    pub computed: bool,
    pub per_vertex: bool,
    /// Moved by a knob since the preset loaded.
    pub touched: bool,
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn table_covers_every_settable_builtin_once() {
        let inputs = [
            Pfv::Time,
            Pfv::Frame,
            Pfv::Bass,
            Pfv::Mid,
            Pfv::Treb,
            Pfv::BassAtt,
            Pfv::MidAtt,
            Pfv::TrebAtt,
            Pfv::Idmx1,
            Pfv::Idmx2,
            Pfv::Idmx3,
            Pfv::Idmx4,
            Pfv::Idmx5,
            Pfv::Idmx6,
            Pfv::Idmx7,
            Pfv::Idmx8,
            Pfv::Osc1,
            Pfv::Osc2,
            Pfv::Osc3,
            Pfv::Osc4,
        ];
        for p in Pfv::ALL {
            let n = PARAMS.iter().filter(|d| d.pfv == p).count();
            assert_eq!(n, usize::from(!inputs.contains(&p)), "{p:?}");
        }
        assert_eq!(PARAMS.len(), 74);
        assert!(PARAMS.iter().all(|d| d.max > d.min));
    }

    #[test]
    fn modes_follow_the_equations() {
        let patch = fnp::parse(
            "zoom=1.01\ndecay=0.9\nper_frame=zoom = zoom + 0.02*bass\nper_frame=rot = 0.1*sin(time)\nper_vertex=dx = 0.01*rad",
        )
        .unwrap();
        let a = analyze(&patch);
        let at = |pfv| &a[PARAMS.iter().position(|d| d.pfv == pfv).unwrap()];
        assert_eq!(at(Pfv::Zoom).mode, Mode::Start); // builds on itself
        assert!(at(Pfv::Zoom).written && at(Pfv::Zoom).computed);
        assert_eq!(at(Pfv::Rot).mode, Mode::Override); // overwritten outright
        assert_eq!(at(Pfv::Decay).mode, Mode::Start); // never assigned
        assert!(at(Pfv::Dx).per_vertex);
    }

    #[test]
    fn knobs_reach_the_frame_in_both_modes() {
        let patch = fnp::parse("zoom=1.01\nper_frame=rot = 0.1*sin(time)").unwrap();
        let mut prog = Program::new(patch.clone(), fnp::MathMode::Ieee);
        let mut pp = PresetParams::new(&patch);
        let zi = find("zoom").unwrap();
        let ri = find("rot").unwrap();
        pp.set_knob(zi, 1.0, &mut prog); // starting value → 1.2
        pp.set_knob(ri, 0.5, &mut prog); // override → 0.0
        let mut v = prog.eval_frame(&fnp::FrameInputs::default());
        pp.apply(&mut v);
        assert!((v.get(Pfv::Zoom) - 1.2).abs() < 1e-6);
        assert_eq!(v.get(Pfv::Rot), 0.0);
        pp.reset(&mut prog);
        let v = prog.eval_frame(&fnp::FrameInputs::default());
        assert!((v.get(Pfv::Zoom) - 1.01).abs() < 1e-6);
    }

    #[test]
    fn no_bundled_preset_uses_the_parameter_channel() {
        let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
        for e in crate::library::scan(&root) {
            let src = String::from_utf8_lossy(&std::fs::read(&e.path).unwrap()).into_owned();
            for row in crate::controls::midi_map(&fnp::parse(&src).unwrap()) {
                assert_ne!(
                    row.channel, DEFAULT_PARAM_CHANNEL,
                    "{} {}",
                    e.name, row.control
                );
            }
        }
    }

    #[test]
    fn every_bundled_preset_analyses() {
        let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
        for e in crate::library::scan(&root) {
            let src = String::from_utf8_lossy(&std::fs::read(&e.path).unwrap()).into_owned();
            let patch = fnp::parse(&src).unwrap();
            assert_eq!(analyze(&patch).len(), PARAMS.len(), "{}", e.name);
        }
    }
}
