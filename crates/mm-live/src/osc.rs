//! OSC control (`flickernoise/src/osc.c`), UDP port 4444 by default.
//!
//! | Address | Arguments | Effect |
//! |---|---|---|
//! | `/variable` | int n, float v | sets `osc<n>` (1–4) |
//! | `/patch` | int n | selects preset n (0-based in the current list) |
//! | `/osd` | string | shows the text on the on-screen display |
//! | `/midi` | midi message | handled like MIDI input |
//! | `/mm/<id>` | float 0.0–1.0 (or none = button press) | any control in the control list (`global.rs`) |
//! | `/preset/<control>` | float 0.0–1.0; encoders: steps (+1 / −1) | a control declared in the playing preset |
//! | `/param/<name>` | float 0.0–1.0 across the parameter's range | any built-in parameter of the playing preset (`params.rs`) |
//! | `/param/reset` | — | all parameters back to the preset's own values |
//!
//! Every message is also reported to the monitor, including ones the app
//! does not understand.

use rosc::{OscPacket, OscType};
use std::net::UdpSocket;

/// Default port, as on the Milkymist One.
pub const OSC_PORT: u16 = 4444;

/// A decoded OSC command.
#[derive(Clone, Debug, PartialEq)]
pub enum OscEvent {
    Variable(usize, f32),
    Patch(i32),
    Osd(String),
    Midi([u8; 3]),
    /// `/mm/<id>`; `None` = no argument (a button press).
    Control(String, Option<f32>),
    /// `/preset/<control>`; `None` = no argument (a button press).
    PresetControl(String, Option<f32>),
    /// `/param/<name>` 0.0–1.0 across the parameter's range; `/param/reset`.
    Param(String, Option<f32>),
    /// Anything else: address and argument type tags, for the monitor.
    Unknown(String, String),
}

fn as_f32(a: &OscType) -> Option<f32> {
    match a {
        OscType::Float(f) => Some(*f),
        OscType::Double(d) => Some(*d as f32),
        OscType::Int(i) => Some(*i as f32),
        _ => None,
    }
}

fn as_i32(a: &OscType) -> Option<i32> {
    match a {
        OscType::Int(i) => Some(*i),
        OscType::Float(f) => Some(*f as i32),
        _ => None,
    }
}

/// A control value: numbers as given, booleans as 1/0.
fn as_value(a: &OscType) -> Option<f32> {
    match a {
        OscType::Bool(b) => Some(if *b { 1.0 } else { 0.0 }),
        OscType::Long(l) => Some(*l as f32),
        other => as_f32(other),
    }
}

fn type_tags(args: &[OscType]) -> String {
    args.iter()
        .map(|a| match a {
            OscType::Int(_) => 'i',
            OscType::Float(_) => 'f',
            OscType::String(_) => 's',
            OscType::Double(_) => 'd',
            OscType::Midi(_) => 'm',
            OscType::Bool(true) => 'T',
            OscType::Bool(false) => 'F',
            _ => '?',
        })
        .collect()
}

/// Decode one UDP payload (messages and bundles).
pub fn decode(bytes: &[u8], out: &mut Vec<OscEvent>) {
    let Ok((_, packet)) = rosc::decoder::decode_udp(bytes) else {
        return;
    };
    fn walk(p: OscPacket, out: &mut Vec<OscEvent>) {
        match p {
            OscPacket::Bundle(b) => b.content.into_iter().for_each(|c| walk(c, out)),
            OscPacket::Message(m) => {
                let a = &m.args;
                match m.addr.as_str() {
                    "/variable" if a.len() >= 2 => {
                        if let (Some(n), Some(v)) = (as_i32(&a[0]), as_f32(&a[1])) {
                            // osc.c: varnr-- then bounds check (1-based)
                            if (1..=4).contains(&n) {
                                out.push(OscEvent::Variable(n as usize - 1, v));
                            }
                        }
                    }
                    "/patch" if !a.is_empty() => {
                        if let Some(n) = as_i32(&a[0]) {
                            out.push(OscEvent::Patch(n));
                        }
                    }
                    "/osd" => {
                        if let Some(OscType::String(s)) = a.first() {
                            out.push(OscEvent::Osd(s.clone()));
                        }
                    }
                    "/midi" => {
                        if let Some(OscType::Midi(m)) = a.first() {
                            out.push(OscEvent::Midi([m.status, m.data1, m.data2]));
                        }
                    }
                    addr if addr.starts_with("/mm/") && addr.len() > 4 => {
                        out.push(OscEvent::Control(
                            addr[4..].to_string(),
                            a.first().and_then(as_value),
                        ));
                    }
                    addr if addr.starts_with("/param/") && addr.len() > 7 => {
                        out.push(OscEvent::Param(
                            addr[7..].to_string(),
                            a.first().and_then(as_value),
                        ));
                    }
                    addr if addr.starts_with("/preset/") && addr.len() > 8 => {
                        out.push(OscEvent::PresetControl(
                            addr[8..].to_string(),
                            a.first().and_then(as_value),
                        ));
                    }
                    addr => out.push(OscEvent::Unknown(addr.to_string(), type_tags(a))),
                }
            }
        }
    }
    walk(packet, out);
}

/// Non-blocking OSC listener.
pub struct OscListener {
    socket: UdpSocket,
    buf: Vec<u8>,
}

impl OscListener {
    pub fn open(port: u16) -> std::io::Result<OscListener> {
        let socket = UdpSocket::bind(("0.0.0.0", port))?;
        socket.set_nonblocking(true)?;
        Ok(OscListener {
            socket,
            buf: vec![0; rosc::decoder::MTU],
        })
    }

    /// Drain pending packets.
    pub fn poll(&mut self, out: &mut Vec<OscEvent>) {
        while let Ok((n, _)) = self.socket.recv_from(&mut self.buf) {
            decode(&self.buf[..n], out);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use rosc::{encoder, OscMessage};

    fn msg(addr: &str, args: Vec<OscType>) -> Vec<u8> {
        encoder::encode(&OscPacket::Message(OscMessage {
            addr: addr.into(),
            args,
        }))
        .unwrap()
    }

    #[test]
    fn decodes_flickernoise_addresses() {
        let mut out = Vec::new();
        decode(
            &msg("/variable", vec![OscType::Int(2), OscType::Float(0.5)]),
            &mut out,
        );
        decode(
            &msg("/variable", vec![OscType::Int(9), OscType::Float(0.5)]),
            &mut out,
        ); // out of range
        decode(&msg("/patch", vec![OscType::Int(3)]), &mut out);
        decode(
            &msg("/osd", vec![OscType::String("hello".into())]),
            &mut out,
        );
        assert_eq!(
            out,
            vec![
                OscEvent::Variable(1, 0.5),
                OscEvent::Patch(3),
                OscEvent::Osd("hello".into())
            ]
        );
    }

    #[test]
    fn decodes_control_addresses() {
        let mut out = Vec::new();
        decode(&msg("/mm/zoom", vec![OscType::Float(0.25)]), &mut out);
        decode(&msg("/mm/next", vec![]), &mut out);
        decode(&msg("/preset/fader1", vec![OscType::Int(1)]), &mut out);
        decode(&msg("/nonsense", vec![OscType::Float(1.0)]), &mut out);
        assert_eq!(
            out,
            vec![
                OscEvent::Control("zoom".into(), Some(0.25)),
                OscEvent::Control("next".into(), None),
                OscEvent::PresetControl("fader1".into(), Some(1.0)),
                OscEvent::Unknown("/nonsense".into(), "f".into()),
            ]
        );
    }
}
