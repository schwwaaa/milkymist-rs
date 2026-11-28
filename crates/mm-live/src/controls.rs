//! MIDI controls bound by patches (`flickernoise/src/renderer/stimuli.c`).
//!
//! A patch declares physical controls in a `midi "Name" { ... }` block and
//! binds variables to them:
//!
//! ```text
//! midi "Gizmo" { main = fader(102); b = button(2, 16); }
//! sensitivity = range(main);
//! ```
//!
//! How a 7-bit controller value becomes a variable value depends on both
//! the control's *device type* (fader/pot, differential encoder, button,
//! switch) and the binding's *function type* (range, unbounded, cyclic,
//! button, switch). This module is a direct port of that 4×5 table and the
//! eight small processors behind it. The device name in the patch is only
//! a label: controls match by channel and controller number from any MIDI
//! input, with channel 0 meaning "any channel".

use fnp::parser::{MidiDevType, MidiFnType, Patch};
use fnp::program::Program;

/// The processors from stimuli.c.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Proc {
    Linear,
    DiffCyclic,
    DiffUnbounded,
    DiffLinear,
    RangeButton,
    DiffButton,
    ButtonSwitch,
}

fn proc_for(dev: MidiDevType, f: MidiFnType) -> Proc {
    use MidiDevType as D;
    use MidiFnType as F;
    match (dev, f) {
        (D::Range, F::Button | F::Switch) => Proc::RangeButton,
        (D::Range, _) => Proc::Linear,
        (D::Differential, F::Range) => Proc::DiffLinear,
        (D::Differential, F::Unbounded) => Proc::DiffUnbounded,
        (D::Differential, F::Cyclic) => Proc::DiffCyclic,
        (D::Differential, F::Button | F::Switch) => Proc::DiffButton,
        (D::Button, F::Switch) => Proc::ButtonSwitch,
        (D::Button, _) => Proc::Linear,
        (D::Switch, _) => Proc::Linear,
    }
}

/// One live binding: variable ← control.
#[derive(Clone, Debug)]
struct Binding {
    variable: usize,
    channel: u8,
    controller: u8,
    proc: Proc,
    /// `ct->last` (an `int` in C).
    last: i32,
}

impl Binding {
    /// Run the processor; returns the new variable value if it changes.
    fn process(&mut self, value: u8) -> Option<f32> {
        let v = value as i32;
        let linear = |x: i32| x as f32 / 127.0;
        match self.proc {
            Proc::Linear => Some(linear(v)),
            Proc::DiffCyclic => {
                if v < 64 {
                    self.last += v;
                } else {
                    self.last -= 128 - v;
                }
                Some(linear(self.last & 0x7f))
            }
            Proc::DiffUnbounded => {
                self.last += if v < 64 { v } else { v - 128 };
                Some(self.last as f32 / 127.0)
            }
            Proc::DiffLinear => {
                if v < 64 {
                    self.last = (self.last + v).min(127);
                } else {
                    self.last -= 128 - v;
                    if self.last & 0x80 != 0 {
                        self.last = 0;
                    }
                }
                Some(linear(self.last))
            }
            Proc::RangeButton => Some(if v > 63 { 1.0 } else { 0.0 }),
            Proc::DiffButton => {
                if v == 0 {
                    None
                } else if v & 0x40 != 0 {
                    Some(0.0)
                } else {
                    Some(1.0)
                }
            }
            Proc::ButtonSwitch => {
                if v == 0 {
                    None
                } else {
                    self.last = (self.last == 0) as i32;
                    Some(self.last as f32)
                }
            }
        }
    }

    fn is_differential(&self) -> bool {
        matches!(
            self.proc,
            Proc::DiffCyclic | Proc::DiffUnbounded | Proc::DiffLinear
        )
    }
}

/// The MIDI state shared by all patches: last value seen per channel and
/// controller (`midi_last`), so a newly loaded patch picks up where the
/// knobs currently are.
#[derive(Clone, Debug)]
pub struct MidiState {
    last: Box<[[u8; 128]; 17]>,
}

impl Default for MidiState {
    fn default() -> Self {
        MidiState {
            last: Box::new([[0; 128]; 17]),
        }
    }
}

/// Bindings of one loaded patch.
#[derive(Clone, Debug, Default)]
pub struct PatchControls {
    bindings: Vec<Binding>,
}

impl PatchControls {
    /// Resolve the patch's bindings. Unknown control names are reported.
    pub fn from_patch(patch: &Patch) -> (PatchControls, Vec<String>) {
        let mut bindings = Vec::new();
        let mut warnings = Vec::new();
        for b in &patch.midi_bindings {
            let control = patch
                .midi_devices
                .iter()
                .flat_map(|d| d.controls.iter())
                .find(|c| c.name == b.control);
            match control {
                Some(c) => bindings.push(Binding {
                    variable: b.variable,
                    channel: c.channel,
                    controller: c.controller,
                    proc: proc_for(c.kind, b.kind),
                    last: 0,
                }),
                None => warnings.push(format!(
                    "\"{}\" is bound to unknown control \"{}\"",
                    patch.symbols[b.variable].name, patch.symbols[b.control].name
                )),
            }
        }
        (PatchControls { bindings }, warnings)
    }

    /// Number of bindings.
    pub fn len(&self) -> usize {
        self.bindings.len()
    }

    pub fn is_empty(&self) -> bool {
        self.bindings.is_empty()
    }

    /// `reset_control` on patch load: set each bound variable from the
    /// current knob position (differential controls restart at 0).
    pub fn reset(&mut self, midi: &MidiState, program: &mut Program) {
        for b in &mut self.bindings {
            let value = if b.is_differential() {
                0
            } else {
                midi.last[b.channel as usize][b.controller as usize]
            };
            if let Some(v) = b.process(value) {
                program.set_control(b.variable, v);
            }
        }
    }

    /// A control change arrived (`stim_midi_ctrl`). `channel` is 1–16.
    /// Returns the symbol ids of the variables it was routed to (for the
    /// MIDI monitor), whether or not their value changed.
    pub fn control_change(
        &mut self,
        channel: u8,
        controller: u8,
        value: u8,
        program: &mut Program,
    ) -> Vec<usize> {
        let mut routed = Vec::new();
        let (ch, ctrl) = (channel.min(16), controller & 0x7f);
        // Exact-channel bindings take priority; "any channel" ones are the fallback.
        let exact = self
            .bindings
            .iter()
            .any(|b| b.channel == ch && b.controller == ctrl);
        let want = if exact { ch } else { 0 };
        for b in self
            .bindings
            .iter_mut()
            .filter(|b| b.channel == want && b.controller == ctrl)
        {
            routed.push(b.variable);
            if let Some(v) = b.process(value & 0x7f) {
                program.set_control(b.variable, v);
            }
        }
        routed
    }
}

/// One row of a preset's MIDI map: a declared control and, if bound, the
/// variable it drives. Unbound controls are listed too (variable `None`).
#[derive(Clone, Debug, PartialEq, serde::Serialize)]
#[serde(rename_all = "camelCase")]
pub struct MidiMapRow {
    /// Label from `midi "Device" { ... }` (informational only).
    pub device: String,
    /// Control name inside the block, e.g. `fader1`.
    pub control: String,
    /// `fader/pot`, `differential`, `button` or `switch`.
    pub control_type: String,
    /// 1–16, or 0 for "any channel".
    pub channel: u8,
    pub cc: u8,
    /// Bound variable, e.g. `whirl`.
    pub variable: Option<String>,
    /// `range`, `unbounded`, `cyclic`, `button` or `switch`.
    pub function: Option<String>,
    /// Symbol id of `variable` (to read its live value).
    #[serde(skip)]
    pub variable_id: Option<usize>,
}

/// Every MIDI control a patch declares, with its bindings, sorted by
/// channel then CC. This is the "MIDI CC list" of a preset.
pub fn midi_map(patch: &Patch) -> Vec<MidiMapRow> {
    let dev_type = |k: MidiDevType| {
        match k {
            MidiDevType::Range => "fader/pot",
            MidiDevType::Differential => "differential",
            MidiDevType::Button => "button",
            MidiDevType::Switch => "switch",
        }
        .to_string()
    };
    let fn_type = |k: MidiFnType| {
        match k {
            MidiFnType::Range => "range",
            MidiFnType::Unbounded => "unbounded",
            MidiFnType::Cyclic => "cyclic",
            MidiFnType::Button => "button",
            MidiFnType::Switch => "switch",
        }
        .to_string()
    };
    let mut rows = Vec::new();
    for d in &patch.midi_devices {
        for c in &d.controls {
            let base = MidiMapRow {
                device: d.name.clone(),
                control: patch.symbols[c.name].name.clone(),
                control_type: dev_type(c.kind),
                channel: c.channel,
                cc: c.controller,
                variable: None,
                function: None,
                variable_id: None,
            };
            let bound: Vec<_> = patch
                .midi_bindings
                .iter()
                .filter(|b| b.control == c.name)
                .collect();
            if bound.is_empty() {
                rows.push(base.clone());
            }
            for b in bound {
                rows.push(MidiMapRow {
                    variable: Some(patch.symbols[b.variable].name.clone()),
                    function: Some(fn_type(b.kind)),
                    variable_id: Some(b.variable),
                    ..base.clone()
                });
            }
        }
    }
    rows.sort_by_key(|r| (r.channel, r.cc));
    rows
}

impl MidiState {
    /// Record a control change (call for every CC, bound or not).
    pub fn record(&mut self, channel: u8, controller: u8, value: u8) {
        let ch = channel.min(16) as usize;
        self.last[ch][(controller & 0x7f) as usize] = value & 0x7f;
        self.last[0][(controller & 0x7f) as usize] = value & 0x7f;
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use fnp::{parse, MathMode};

    fn setup(src: &str) -> (Program, PatchControls) {
        let patch = parse(src).unwrap();
        let (c, w) = PatchControls::from_patch(&patch);
        assert!(w.is_empty(), "{w:?}");
        (Program::new(patch, MathMode::Ieee), c)
    }

    #[test]
    fn fader_maps_linearly() {
        let (mut p, mut c) =
            setup("midi \"x\" { f = fader(7); }\nv = range(f);\nper_frame:\n q1 = v;");
        let v = p.patch().symbol("v").unwrap();
        c.control_change(5, 7, 127, &mut p);
        assert_eq!(p.variable(v), 1.0);
        c.control_change(5, 7, 0, &mut p);
        assert_eq!(p.variable(v), 0.0);
    }

    #[test]
    fn channel_specific_beats_any_channel() {
        let (mut p, mut c) = setup(
            "midi \"x\" { a = fader(7); b = fader(2, 7); }\nva = range(a);\nvb = range(b);\nper_frame:\n q1 = va + vb;",
        );
        let (va, vb) = (
            p.patch().symbol("va").unwrap(),
            p.patch().symbol("vb").unwrap(),
        );
        c.control_change(2, 7, 127, &mut p);
        assert_eq!((p.variable(va), p.variable(vb)), (0.0, 1.0));
        c.control_change(3, 7, 127, &mut p);
        assert_eq!(p.variable(va), 1.0);
    }

    #[test]
    fn differential_encoder_and_switch() {
        let (mut p, mut c) = setup(
            "midi \"x\" { e = differential(10); s = button(11); }\nv = range(e);\nt = switch(s);\nper_frame:\n q1 = v + t;",
        );
        let (v, t) = (
            p.patch().symbol("v").unwrap(),
            p.patch().symbol("t").unwrap(),
        );
        for _ in 0..3 {
            c.control_change(1, 10, 10, &mut p); // +10 each
        }
        assert!((p.variable(v) - 30.0 / 127.0).abs() < 1e-6);
        c.control_change(1, 10, 128 - 50, &mut p); // -50 → clamps to 0
        assert_eq!(p.variable(v), 0.0);
        c.control_change(1, 11, 127, &mut p);
        assert_eq!(p.variable(t), 1.0);
        c.control_change(1, 11, 0, &mut p); // release ignored
        c.control_change(1, 11, 127, &mut p);
        assert_eq!(p.variable(t), 0.0);
    }

    #[test]
    fn reset_picks_up_current_knob() {
        let (mut p, mut c) =
            setup("midi \"x\" { f = fader(7); }\nv = range(f);\nper_frame:\n q1 = v;");
        let v = p.patch().symbol("v").unwrap();
        let mut m = MidiState::default();
        m.record(1, 7, 127);
        c.reset(&m, &mut p);
        assert_eq!(p.variable(v), 1.0);
    }

    #[test]
    fn raindance_map_lists_faderfox_layout() {
        let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"))
            .join("../../presets/demo/raindance/raindance.fnp");
        let patch = parse(&String::from_utf8_lossy(&std::fs::read(root).unwrap())).unwrap();
        let map = midi_map(&patch);
        let f1 = map.iter().find(|r| r.control == "fader1").unwrap();
        assert_eq!(
            (f1.channel, f1.cc, f1.variable.as_deref()),
            (1, 7, Some("whirl"))
        );
        assert_eq!(f1.control_type, "fader/pot");
        let joy = map.iter().find(|r| r.control == "joy1x").unwrap();
        assert_eq!(
            (joy.channel, joy.cc, joy.variable.as_deref()),
            (9, 1, Some("xoff"))
        );
    }

    #[test]
    fn every_preset_resolves_its_bindings() {
        let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
        for e in std::fs::read_dir(&root).unwrap() {
            let path = e.unwrap().path();
            if path.extension().is_some_and(|x| x == "fnp") {
                let src = String::from_utf8_lossy(&std::fs::read(&path).unwrap()).into_owned();
                let patch = parse(&src).unwrap();
                let (_, w) = PatchControls::from_patch(&patch);
                assert!(w.is_empty(), "{}: {w:?}", path.display());
            }
        }
    }
}
