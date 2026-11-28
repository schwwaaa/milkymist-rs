//! The control list: everything you can drive by **MIDI or OSC**, on every
//! preset. Each entry has an id; its OSC address is `/mm/<id>` and its MIDI
//! CC is set in the Control tab (defaults CC 70–91, any channel).
//!
//! Three groups:
//!
//! * **Picture** — act on the playing preset's output (below).
//! * **Presets** — previous / next / blackout / show title.
//! * **App** — live settings: auto-switch, interval, random, titles, HD
//!   softening, A/B compare, aspect, feedback size, audio gain.
//!
//! Values: MIDI 0–127; OSC 0.0–1.0 (scaled to 0–127). Buttons fire when
//! the value rises above half (MIDI > 63, OSC > 0.5); an OSC message with
//! no argument is a press.
//!
//! Picture controls act on a preset's
//! *output*, after its equations have run for the frame, so a preset cannot
//! overwrite them:
//!
//! * Picture motion (zoom, rotation, move X/Y) transforms the warp mesh, the
//!   33×33 grid of texture coordinates that decides where each part of the
//!   feedback image is copied from. Scaling the grid about its centre
//!   zooms, rotating it rotates, shifting it moves.
//! * Everything else adjusts a per-frame value (decay, wave_a, video_a,
//!   video_echo_alpha) before the frame is planned.
//!
//! Every control is **neutral until it receives its first MIDI message**,
//! so presets look exactly as written until you touch a knob.
//! Centre-detent controls (zoom, rotation, move) are neutral at 64.

use crate::settings::GlobalBinding;
use fnp::{FrameValues, Mesh, Pfv};
use serde::Serialize;

/// What a control does.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Action {
    // Picture
    Zoom,
    Rotate,
    MoveX,
    MoveY,
    Trails,
    WaveBrightness,
    CameraMix,
    Echo,
    // Presets
    PreviousPreset,
    NextPreset,
    Blackout,
    ShowTitle,
    // App settings
    AutoSwitch,
    AutoInterval,
    Random,
    Titles,
    Soften,
    Compare,
    Aspect,
    FeedbackSize,
    AudioGain,
    ResetParams,
}

/// One entry of the control list.
pub struct ControlDef {
    /// Id; OSC address is `/mm/<id>`.
    pub id: &'static str,
    pub label: &'static str,
    /// "Picture", "Presets" or "App".
    pub group: &'static str,
    pub help: &'static str,
    pub action: Action,
}

const fn c(
    id: &'static str,
    label: &'static str,
    group: &'static str,
    help: &'static str,
    action: Action,
) -> ControlDef {
    ControlDef {
        id,
        label,
        group,
        help,
        action,
    }
}

/// Every control, in display order. Default CCs are 70 + index.
pub const CONTROLS: &[ControlDef] = &[
    c(
        "zoom",
        "Zoom",
        "Picture",
        "centre = as written; up zooms in, down zooms out",
        Action::Zoom,
    ),
    c(
        "rotate",
        "Rotation",
        "Picture",
        "centre = as written; up/down spin either way",
        Action::Rotate,
    ),
    c(
        "moveX",
        "Move X",
        "Picture",
        "centre = as written; drifts the image sideways",
        Action::MoveX,
    ),
    c(
        "moveY",
        "Move Y",
        "Picture",
        "centre = as written; drifts the image up/down",
        Action::MoveY,
    ),
    c(
        "trails",
        "Trails",
        "Picture",
        "max = as written; lower = shorter trails",
        Action::Trails,
    ),
    c(
        "wave",
        "Waveform brightness",
        "Picture",
        "centre = as written; 0 hides it, max doubles it",
        Action::WaveBrightness,
    ),
    c(
        "camera",
        "Camera mix",
        "Picture",
        "adds the video input to any preset (0 = none; builds up fast)",
        Action::CameraMix,
    ),
    c(
        "echo",
        "Echo",
        "Picture",
        "video echo amount (0 = as written)",
        Action::Echo,
    ),
    c(
        "prev",
        "Previous preset",
        "Presets",
        "button",
        Action::PreviousPreset,
    ),
    c(
        "next",
        "Next preset",
        "Presets",
        "button",
        Action::NextPreset,
    ),
    c(
        "blackout",
        "Blackout",
        "Presets",
        "button: toggles",
        Action::Blackout,
    ),
    c(
        "title",
        "Show title",
        "Presets",
        "button: shows the preset name on the output",
        Action::ShowTitle,
    ),
    c(
        "auto",
        "Auto-switch",
        "App",
        "button: toggles auto-switch",
        Action::AutoSwitch,
    ),
    c(
        "interval",
        "Auto-switch interval",
        "App",
        "5 s (0) … 120 s (max)",
        Action::AutoInterval,
    ),
    c(
        "random",
        "Random order",
        "App",
        "button: toggles",
        Action::Random,
    ),
    c(
        "titles",
        "Titles on change",
        "App",
        "button: toggles showing the name on preset change",
        Action::Titles,
    ),
    c(
        "soften",
        "HD softening",
        "App",
        "button: toggles",
        Action::Soften,
    ),
    c(
        "compare",
        "A/B compare",
        "App",
        "button: toggles (512 left, HD right)",
        Action::Compare,
    ),
    c(
        "aspect",
        "Aspect",
        "App",
        "button: stretch → 4:3 bars → 4:3 crop",
        Action::Aspect,
    ),
    c(
        "size",
        "Feedback size",
        "App",
        "5 steps: 512, 1024, 2048, 4096, 8192",
        Action::FeedbackSize,
    ),
    c(
        "gain",
        "Audio gain",
        "App",
        "0.1× (0) … 1× (centre) … 8× (max)",
        Action::AudioGain,
    ),
    c(
        "reset",
        "Reset preset parameters",
        "Presets",
        "button: every preset parameter back to the preset's own value",
        Action::ResetParams,
    ),
];

/// Default CCs: 70 + position in [`CONTROLS`] (70–91), any channel. None of
/// the bundled presets use these, so they never collide with a preset's own
/// controls.
pub fn default_bindings() -> Vec<GlobalBinding> {
    CONTROLS
        .iter()
        .enumerate()
        .map(|(i, d)| GlobalBinding {
            id: d.id.to_string(),
            channel: 0,
            cc: 70 + i as u8,
        })
        .collect()
}

/// OSC address of a control.
pub fn osc_address(id: &str) -> String {
    format!("/mm/{id}")
}

/// OSC 0.0–1.0 → the 0–127 a MIDI CC would carry.
pub fn osc_to_7bit(v: f32) -> u8 {
    (v.clamp(0.0, 1.0) * 127.0).round() as u8
}

/// Something the runtime must do (presets or app settings).
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Effect {
    Previous,
    Next,
    Blackout,
    ShowTitle,
    ToggleAuto,
    ToggleRandom,
    ToggleTitles,
    ToggleSoften,
    ToggleCompare,
    CycleAspect,
    /// Seconds.
    Interval(f32),
    /// 512…8192.
    FeedbackSize(u32),
    Gain(f32),
    ResetParams,
}

/// Live state of the controls.
#[derive(Clone, Debug, Default)]
pub struct GlobalControls {
    /// Last value 0–127 per control in [`CONTROLS`] order; `None` = untouched.
    values: Vec<Option<u8>>,
}

/// One row for the UI.
#[derive(Clone, Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct GlobalRow {
    pub id: String,
    pub label: String,
    pub group: String,
    pub help: String,
    /// `/mm/<id>`
    pub osc: String,
    pub channel: u8,
    pub cc: u8,
    /// Last received value, `None` until moved.
    pub value: Option<u8>,
}

impl GlobalControls {
    pub fn new() -> Self {
        GlobalControls {
            values: vec![None; CONTROLS.len()],
        }
    }

    fn index(id: &str) -> Option<usize> {
        CONTROLS.iter().position(|c| c.id == id)
    }

    /// Feed a MIDI control change. Returns the labels it reached and the
    /// effects to execute.
    pub fn control_change(
        &mut self,
        bindings: &[GlobalBinding],
        channel: u8,
        cc: u8,
        value: u8,
    ) -> (Vec<&'static str>, Vec<Effect>) {
        let mut labels = Vec::new();
        let mut effects = Vec::new();
        let hits: Vec<usize> = bindings
            .iter()
            .filter(|b| b.cc == cc && (b.channel == 0 || b.channel == channel))
            .filter_map(|b| Self::index(&b.id))
            .collect();
        for i in hits {
            labels.push(CONTROLS[i].label);
            effects.extend(self.set_index(i, value));
        }
        (labels, effects)
    }

    /// Set a control by id (OSC `/mm/<id>`), value 0–127.
    pub fn set(&mut self, id: &str, value: u8) -> Option<(&'static str, Vec<Effect>)> {
        let i = Self::index(id)?;
        Some((CONTROLS[i].label, self.set_index(i, value)))
    }

    fn set_index(&mut self, i: usize, value: u8) -> Vec<Effect> {
        let was = self.values[i];
        self.values[i] = Some(value);
        // Buttons fire on the press edge (crossing above 63).
        let pressed = value > 63 && was.is_none_or(|w| w <= 63);
        let v = value as f32 / 127.0;
        let effect = match CONTROLS[i].action {
            Action::PreviousPreset if pressed => Some(Effect::Previous),
            Action::NextPreset if pressed => Some(Effect::Next),
            Action::Blackout if pressed => Some(Effect::Blackout),
            Action::ShowTitle if pressed => Some(Effect::ShowTitle),
            Action::AutoSwitch if pressed => Some(Effect::ToggleAuto),
            Action::Random if pressed => Some(Effect::ToggleRandom),
            Action::Titles if pressed => Some(Effect::ToggleTitles),
            Action::Soften if pressed => Some(Effect::ToggleSoften),
            Action::Compare if pressed => Some(Effect::ToggleCompare),
            Action::Aspect if pressed => Some(Effect::CycleAspect),
            Action::ResetParams if pressed => Some(Effect::ResetParams),
            Action::AutoInterval => Some(Effect::Interval((5.0 + 115.0 * v).round())),
            Action::FeedbackSize => Some(Effect::FeedbackSize(
                512 << ((value as u32 * 5 / 128).min(4)),
            )),
            // 0 → 0.1×, 64 → 1×, 127 → 8×
            Action::AudioGain => Some(Effect::Gain(if value <= 64 {
                0.1 + 0.9 * value as f32 / 64.0
            } else {
                1.0 + 7.0 * (value as f32 - 64.0) / 63.0
            })),
            _ => None,
        };
        effect.into_iter().collect()
    }

    /// 0–1 value, if touched.
    fn get(&self, a: Action) -> Option<f32> {
        let i = CONTROLS.iter().position(|c| c.action == a)?;
        self.values[i].map(|v| v as f32 / 127.0)
    }

    /// −1…+1 around the centre detent (64 = 0), if touched.
    fn centred(&self, a: Action) -> Option<f32> {
        let i = CONTROLS.iter().position(|c| c.action == a)?;
        self.values[i].map(|v| ((v as f32 - 64.0) / 63.0).clamp(-1.0, 1.0))
    }

    /// Adjust per-frame values (call after `eval_frame`, before planning).
    pub fn apply_values(&self, v: &mut FrameValues) {
        if let Some(t) = self.get(Action::Trails) {
            // 127 keeps the preset's decay; 0 makes trails vanish quickly.
            v.values[Pfv::Decay.index()] *= 0.80 + 0.20 * t;
        }
        if let Some(w) = self.get(Action::WaveBrightness) {
            v.values[Pfv::WaveA.index()] *= w * 127.0 / 64.0;
        }
        if let Some(c) = self.get(Action::CameraMix) {
            // The camera is *added* into the feedback every frame, so even
            // modest amounts build up. A squared curve gives fine control at
            // the low end; full scale (0.75) matches the brightest presets.
            v.values[Pfv::VideoA.index()] = v.values[Pfv::VideoA.index()].max(0.75 * c * c);
        }
        if let Some(e) = self.get(Action::Echo) {
            v.values[Pfv::VideoEchoAlpha.index()] = v.values[Pfv::VideoEchoAlpha.index()].max(e);
        }
    }

    /// Transform the warp mesh (call after `eval_mesh`). `texsize` is the
    /// feedback size the mesh was made for.
    pub fn apply_mesh(&self, mesh: &mut Mesh, texsize: u32) {
        let zoom = self.centred(Action::Zoom).unwrap_or(0.0);
        let rot = self.centred(Action::Rotate).unwrap_or(0.0);
        let mx = self.centred(Action::MoveX).unwrap_or(0.0);
        let my = self.centred(Action::MoveY).unwrap_or(0.0);
        if zoom == 0.0 && rot == 0.0 && mx == 0.0 && my == 0.0 {
            return;
        }
        // Per-frame amounts at full deflection: ±10 % zoom, ±0.1 rad,
        // ±2 % of the image. Feedback compounds them every frame.
        let scale = 1.0 + 0.10 * zoom;
        let (s, c) = (0.1 * rot).sin_cos();
        let size = (texsize as f32) * 64.0; // mesh units: 1/64 texel
        let centre = size / 2.0;
        let (dx, dy) = (-0.02 * mx * size, -0.02 * my * size);
        for p in &mut mesh.points {
            let x = (p[0] as f32 - centre) / scale;
            let y = (p[1] as f32 - centre) / scale;
            p[0] = (centre + x * c - y * s + dx).round() as i32;
            p[1] = (centre + x * s + y * c + dy).round() as i32;
        }
    }

    /// Rows for the UI.
    pub fn rows(&self, bindings: &[GlobalBinding]) -> Vec<GlobalRow> {
        CONTROLS
            .iter()
            .enumerate()
            .map(|(i, d)| {
                let b = bindings.iter().find(|b| b.id == d.id);
                GlobalRow {
                    id: d.id.to_string(),
                    label: d.label.to_string(),
                    group: d.group.to_string(),
                    help: d.help.to_string(),
                    osc: osc_address(d.id),
                    channel: b.map_or(0, |b| b.channel),
                    cc: b.map_or(0, |b| b.cc),
                    value: self.values[i],
                }
            })
            .collect()
    }

    /// Return every control to neutral.
    pub fn reset(&mut self) {
        self.values.iter_mut().for_each(|v| *v = None);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn untouched_controls_change_nothing() {
        let g = GlobalControls::new();
        let mut mesh = Mesh {
            points: vec![[100, 200], [3000, 4000]],
        };
        let before = mesh.points.clone();
        g.apply_mesh(&mut mesh, 512);
        assert_eq!(mesh.points, before);
        let mut v = FrameValues {
            values: [0.5; fnp::builtins::PFV_COUNT],
        };
        g.apply_values(&mut v);
        assert_eq!(v.get(Pfv::Decay), 0.5);
    }

    #[test]
    fn centre_detent_is_neutral_and_buttons_fire_once() {
        let b = default_bindings();
        let mut g = GlobalControls::new();
        let (labels, _) = g.control_change(&b, 5, 70, 64); // zoom at centre
        assert_eq!(labels, vec!["Zoom"]);
        let mut mesh = Mesh {
            points: vec![[123, 456]],
        };
        g.apply_mesh(&mut mesh, 512);
        assert_eq!(mesh.points, vec![[123, 456]]);
        // next-preset button: one trigger per press
        assert_eq!(g.control_change(&b, 1, 79, 127).1, vec![Effect::Next]);
        assert!(g.control_change(&b, 1, 79, 127).1.is_empty());
        g.control_change(&b, 1, 79, 0);
        assert_eq!(g.control_change(&b, 1, 79, 127).1, vec![Effect::Next]);
        // the same control by OSC id
        g.set("next", 0);
        assert_eq!(
            g.set("next", osc_to_7bit(1.0)).unwrap().1,
            vec![Effect::Next]
        );
    }

    #[test]
    fn app_settings_map_to_effects() {
        let mut g = GlobalControls::new();
        assert_eq!(g.set("size", 0).unwrap().1, vec![Effect::FeedbackSize(512)]);
        assert_eq!(
            g.set("size", 127).unwrap().1,
            vec![Effect::FeedbackSize(8192)]
        );
        assert_eq!(
            g.set("size", 64).unwrap().1,
            vec![Effect::FeedbackSize(2048)]
        );
        assert_eq!(g.set("gain", 64).unwrap().1, vec![Effect::Gain(1.0)]);
        assert_eq!(g.set("interval", 0).unwrap().1, vec![Effect::Interval(5.0)]);
        assert_eq!(g.set("aspect", 127).unwrap().1, vec![Effect::CycleAspect]);
        assert!(g.set("nonexistent", 1).is_none());
        // every control has a unique id and default CC
        let b = default_bindings();
        let mut ccs: Vec<u8> = b.iter().map(|b| b.cc).collect();
        ccs.dedup();
        assert_eq!(ccs.len(), CONTROLS.len());
        assert_eq!(*ccs.last().unwrap(), 91);
    }

    #[test]
    fn camera_mix_sets_video_a() {
        let b = default_bindings();
        let mut g = GlobalControls::new();
        g.control_change(&b, 1, 76, 127);
        let mut v = FrameValues {
            values: [0.0; fnp::builtins::PFV_COUNT],
        };
        g.apply_values(&mut v);
        assert_eq!(v.get(Pfv::VideoA), 0.75);
    }

    #[test]
    fn no_bundled_preset_uses_the_default_global_ccs() {
        let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
        let defaults: Vec<u8> = default_bindings().iter().map(|b| b.cc).collect();
        for e in crate::library::scan(&root) {
            let src = String::from_utf8_lossy(&std::fs::read(&e.path).unwrap()).into_owned();
            let patch = fnp::parse(&src).unwrap();
            for row in crate::controls::midi_map(&patch) {
                assert!(!defaults.contains(&row.cc), "{} uses CC {}", e.name, row.cc);
            }
        }
    }
}
