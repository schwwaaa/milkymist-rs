//! MIDI input via `midir` (CoreMIDI on macOS).
//!
//! Every connected input port feeds one channel of [`MidiEvent`]s. Control
//! changes drive patch controls; program changes select presets.

use midir::{MidiInput, MidiInputConnection};
use std::sync::mpsc::Sender;

/// A MIDI message the runtime cares about. Channels are 1–16.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MidiEvent {
    ControlChange {
        channel: u8,
        controller: u8,
        value: u8,
    },
    ProgramChange {
        channel: u8,
        program: u8,
    },
    NoteOn {
        channel: u8,
        note: u8,
        velocity: u8,
    },
    NoteOff {
        channel: u8,
        note: u8,
    },
    /// 14-bit, centre 8192.
    PitchBend {
        channel: u8,
        value: u16,
    },
    /// Anything else (aftertouch, clock, sysex…), shown in the monitor only.
    Other {
        status: u8,
    },
}

/// Port index used for MIDI that arrives via OSC `/midi`.
pub const OSC_PORT_INDEX: usize = usize::MAX;

/// Decode a raw MIDI message.
pub fn decode(msg: &[u8]) -> Option<MidiEvent> {
    let status = *msg.first()?;
    let channel = (status & 0x0f) + 1;
    match status & 0xf0 {
        0xb0 if msg.len() >= 3 => Some(MidiEvent::ControlChange {
            channel,
            controller: msg[1] & 0x7f,
            value: msg[2] & 0x7f,
        }),
        0xc0 if msg.len() >= 2 => Some(MidiEvent::ProgramChange {
            channel,
            program: msg[1] & 0x7f,
        }),
        0x90 if msg.len() >= 3 && msg[2] > 0 => Some(MidiEvent::NoteOn {
            channel,
            note: msg[1] & 0x7f,
            velocity: msg[2],
        }),
        0x90 | 0x80 if msg.len() >= 3 => Some(MidiEvent::NoteOff {
            channel,
            note: msg[1] & 0x7f,
        }),
        0xe0 if msg.len() >= 3 => Some(MidiEvent::PitchBend {
            channel,
            value: (msg[1] as u16 & 0x7f) | ((msg[2] as u16 & 0x7f) << 7),
        }),
        // Timing clock and active sensing would flood the monitor.
        0xf0 if status == 0xf8 || status == 0xfe => None,
        _ => Some(MidiEvent::Other { status }),
    }
}

/// Names of the available MIDI input ports.
pub fn list_ports() -> Result<Vec<String>, String> {
    let input = MidiInput::new("milkymist-rs probe").map_err(|e| e.to_string())?;
    Ok(input
        .ports()
        .iter()
        .filter_map(|p| input.port_name(p).ok())
        .collect())
}

/// Open connections; dropping this closes them.
pub struct MidiInputs {
    connections: Vec<MidiInputConnection<()>>,
    names: Vec<String>,
}

impl MidiInputs {
    /// Connect to the named ports, or to every port when `only` is `None`.
    pub fn open(
        only: Option<&[String]>,
        tx: Sender<(usize, MidiEvent)>,
    ) -> (MidiInputs, Vec<String>) {
        let mut errors = Vec::new();
        let mut connections = Vec::new();
        let mut names = Vec::new();
        let probe = match MidiInput::new("milkymist-rs") {
            Ok(i) => i,
            Err(e) => {
                return (
                    MidiInputs { connections, names },
                    vec![format!("MIDI unavailable: {e}")],
                )
            }
        };
        for port in probe.ports() {
            let Ok(name) = probe.port_name(&port) else {
                continue;
            };
            if only.is_some_and(|o| !o.contains(&name)) {
                continue;
            }
            let input = match MidiInput::new("milkymist-rs") {
                Ok(i) => i,
                Err(e) => {
                    errors.push(e.to_string());
                    continue;
                }
            };
            let tx = tx.clone();
            let index = names.len(); // position in `names()` once connected
            match input.connect(
                &port,
                "milkymist-rs-in",
                move |_, msg, _| {
                    if let Some(ev) = decode(msg) {
                        let _ = tx.send((index, ev));
                    }
                },
                (),
            ) {
                Ok(c) => {
                    connections.push(c);
                    names.push(name);
                }
                Err(e) => errors.push(format!("{name}: {e}")),
            }
        }
        (MidiInputs { connections, names }, errors)
    }

    /// Ports currently connected.
    pub fn names(&self) -> &[String] {
        &self.names
    }

    pub fn len(&self) -> usize {
        self.connections.len()
    }

    pub fn is_empty(&self) -> bool {
        self.connections.is_empty()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn decodes_messages() {
        assert_eq!(
            decode(&[0xb2, 7, 100]),
            Some(MidiEvent::ControlChange {
                channel: 3,
                controller: 7,
                value: 100
            })
        );
        assert_eq!(
            decode(&[0xc0, 5]),
            Some(MidiEvent::ProgramChange {
                channel: 1,
                program: 5
            })
        );
        assert_eq!(
            decode(&[0x90, 60, 0]), // note-on with velocity 0 = note-off
            Some(MidiEvent::NoteOff {
                channel: 1,
                note: 60
            })
        );
        assert_eq!(
            decode(&[0xe0, 0, 64]),
            Some(MidiEvent::PitchBend {
                channel: 1,
                value: 8192
            })
        );
        assert_eq!(decode(&[0xf8]), None);
    }
}
