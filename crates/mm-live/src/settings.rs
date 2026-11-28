//! All user settings, serialisable to JSON (the app stores them in its
//! config folder). Every field has a default, so older settings files keep
//! loading after new options are added.

use crate::artnet::ArtNetSettings;
use serde::{Deserialize, Serialize};
use std::path::PathBuf;

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct RenderSettings {
    /// "smooth": presets' logic at 24 Hz, picture at `fps` with 10-bit
    /// colour (see `smooth.rs`). "exact": the original — 24 fps clocked by
    /// the audio, RGB565, bit-exact with the hardware.
    pub mode: String,
    /// Frames per second in smooth mode (24–240; match the display).
    pub fps: u32,
    /// Feedback image size: 512 = original; 1024–8192 = high resolution.
    pub texsize: u32,
    /// "pfpu" (authentic) or "ieee".
    pub math: String,
    /// "stretch" (original), "fit" (4:3 with bars) or "fill" (4:3 cropped).
    pub aspect: String,
    /// Add the 512-equivalent per-frame blur above 512.
    pub soften: bool,
    /// Show 512 (left) and `texsize` (right) side by side.
    pub compare: bool,
}

impl Default for RenderSettings {
    fn default() -> Self {
        RenderSettings {
            mode: "smooth".into(),
            fps: 60,
            texsize: 4096,
            math: "pfpu".into(),
            aspect: "stretch".into(),
            soften: false,
            compare: false,
        }
    }
}

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct AudioSettings {
    pub enabled: bool,
    /// Input device name; `None` = system default.
    pub device: Option<String>,
    /// Input gain (1.0 = unchanged). The original expected line level.
    pub gain: f32,
}

impl Default for AudioSettings {
    fn default() -> Self {
        AudioSettings {
            enabled: true,
            device: None,
            gain: 1.0,
        }
    }
}

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct MidiSettings {
    pub enabled: bool,
    /// Ports to open; `None` = all.
    pub ports: Option<Vec<String>>,
    /// Program change n selects preset n of the playlist.
    pub program_change_selects: bool,
    /// CC assignments of the global controls (work on every preset).
    pub global: Vec<GlobalBinding>,
    /// MIDI channel reserved for preset parameters (CC n = parameter n);
    /// 0 turns parameter CCs off.
    pub param_channel: u8,
}

/// Which CC drives one global control (see `global.rs`).
#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(rename_all = "camelCase")]
pub struct GlobalBinding {
    /// Control id, e.g. "zoom".
    pub id: String,
    /// 1–16, or 0 = any channel.
    pub channel: u8,
    pub cc: u8,
}

impl Default for MidiSettings {
    fn default() -> Self {
        MidiSettings {
            enabled: true,
            ports: None,
            program_change_selects: true,
            global: crate::global::default_bindings(),
            param_channel: crate::params::DEFAULT_PARAM_CHANNEL,
        }
    }
}

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct OscSettings {
    pub enabled: bool,
    pub port: u16,
}

impl Default for OscSettings {
    fn default() -> Self {
        OscSettings {
            enabled: true,
            port: crate::osc::OSC_PORT,
        }
    }
}

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct VideoSettings {
    /// "off", "camera" or "file".
    pub mode: String,
    pub camera_index: usize,
    /// Still image or folder of frames.
    pub file: Option<PathBuf>,
}

impl Default for VideoSettings {
    fn default() -> Self {
        VideoSettings {
            mode: "off".into(),
            camera_index: 0,
            file: None,
        }
    }
}

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct PerformanceSettings {
    /// Switch presets automatically.
    pub auto_switch: bool,
    pub interval_seconds: f32,
    /// Random instead of playlist order.
    pub random: bool,
    /// Show the preset name on screen when it changes.
    pub osd_titles: bool,
}

impl Default for PerformanceSettings {
    fn default() -> Self {
        PerformanceSettings {
            auto_switch: false,
            interval_seconds: 30.0,
            random: false,
            osd_titles: true,
        }
    }
}

#[derive(Clone, Debug, Default, Serialize, Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct Settings {
    pub render: RenderSettings,
    pub audio: AudioSettings,
    pub midi: MidiSettings,
    pub osc: OscSettings,
    pub artnet: ArtNetSettings,
    pub video: VideoSettings,
    pub performance: PerformanceSettings,
}

impl Settings {
    /// Settings saved by an older version may lack controls added since:
    /// give those their default CC (unless that CC is already taken).
    pub fn fill_missing_controls(&mut self) {
        let list = &mut self.midi.global;
        list.retain(|b| crate::global::CONTROLS.iter().any(|c| c.id == b.id));
        for d in crate::global::default_bindings() {
            if !list.iter().any(|b| b.id == d.id) {
                let taken = list.iter().any(|b| b.cc == d.cc);
                list.push(GlobalBinding {
                    cc: if taken { 0 } else { d.cc },
                    ..d
                });
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn old_control_lists_gain_new_controls() {
        let mut s: Settings =
            serde_json::from_str(r#"{"midi":{"global":[{"id":"zoom","channel":0,"cc":20}]}}"#)
                .unwrap();
        s.fill_missing_controls();
        assert_eq!(s.midi.global.len(), crate::global::CONTROLS.len());
        assert_eq!(
            s.midi.global.iter().find(|b| b.id == "zoom").unwrap().cc,
            20
        );
        assert_eq!(
            s.midi.global.iter().find(|b| b.id == "gain").unwrap().cc,
            90
        );
    }

    #[test]
    fn partial_json_fills_defaults() {
        let s: Settings = serde_json::from_str(r#"{"render":{"texsize":2048}}"#).unwrap();
        assert_eq!(s.render.texsize, 2048);
        assert_eq!(s.render.math, "pfpu");
        assert_eq!(s.osc.port, 4444);
    }
}
