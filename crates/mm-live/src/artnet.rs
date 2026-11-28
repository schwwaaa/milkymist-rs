//! DMX over the network (Art-Net 4, UDP port 6454).
//!
//! The Milkymist One had two physical DMX512 ports. Modern rigs usually
//! reach DMX through Art-Net nodes, so this port speaks Art-Net instead:
//!
//! * **In** (`idmx1`–`idmx8`): channels of one universe, mapped like the
//!   original's `idmxN` settings (default: channels 1–8), scaled 0–255 →
//!   0–1 (`get_dmx_variables` in sampler.c).
//! * **Out** (`dmx1`–`dmx8`): patch values clamped to 0–1 and scaled to
//!   0–255 (`update_dmx_outputs` in raster.c), sent once per frame.

use std::net::{SocketAddr, UdpSocket};

/// Standard Art-Net UDP port.
pub const ARTNET_PORT: u16 = 6454;
const ID: &[u8; 8] = b"Art-Net\0";
const OP_DMX: u16 = 0x5000;

/// Build an ArtDmx packet for `universe` (15-bit port address).
pub fn build_artdmx(universe: u16, sequence: u8, data: &[u8]) -> Vec<u8> {
    let len = data.len().clamp(2, 512);
    let len = len + (len & 1); // must be even
    let mut p = Vec::with_capacity(18 + len);
    p.extend_from_slice(ID);
    p.extend_from_slice(&OP_DMX.to_le_bytes());
    p.extend_from_slice(&[0, 14]); // protocol version 14, high byte first
    p.push(sequence);
    p.push(0); // physical
    p.extend_from_slice(&(universe & 0x7fff).to_le_bytes()); // SubUni, Net
    p.extend_from_slice(&(len as u16).to_be_bytes());
    let mut body = data.to_vec();
    body.resize(len, 0);
    p.extend_from_slice(&body);
    p
}

/// Parse an ArtDmx packet: `(universe, channel data)`.
pub fn parse_artdmx(p: &[u8]) -> Option<(u16, &[u8])> {
    if p.len() < 18 || &p[..8] != ID || u16::from_le_bytes([p[8], p[9]]) != OP_DMX {
        return None;
    }
    let universe = u16::from_le_bytes([p[14], p[15]]) & 0x7fff;
    let len = u16::from_be_bytes([p[16], p[17]]) as usize;
    let data = p.get(18..18 + len.min(512))?;
    Some((universe, data))
}

/// DMX input to `idmx` values: channel numbers are 1-based.
pub fn idmx_from_universe(data: &[u8], channels: &[u16; 8]) -> [f32; 8] {
    channels.map(|c| {
        data.get((c as usize).wrapping_sub(1))
            .map_or(0.0, |&v| v as f32 / 255.0)
    })
}

/// `dmx1..8` patch values to DMX bytes (`update_dmx_outputs`).
pub fn dmx_bytes(values: [f32; 8]) -> [u8; 8] {
    values.map(|v| {
        if v > 1.0 {
            255
        } else if v < 0.0 || v.is_nan() {
            0
        } else {
            (v as f64 * 255.0) as u8
        }
    })
}

/// Art-Net settings.
#[derive(Clone, Debug, serde::Serialize, serde::Deserialize, PartialEq)]
#[serde(default, rename_all = "camelCase")]
pub struct ArtNetSettings {
    pub input_enabled: bool,
    pub input_universe: u16,
    /// DMX channel (1–512) feeding each of `idmx1`–`idmx8`.
    pub input_channels: [u16; 8],
    pub output_enabled: bool,
    pub output_universe: u16,
    /// First DMX channel written by `dmx1` (the next 7 follow).
    pub output_start: u16,
    /// Destination, e.g. a node's IP or the broadcast address.
    pub output_address: String,
}

impl Default for ArtNetSettings {
    fn default() -> Self {
        ArtNetSettings {
            input_enabled: false,
            input_universe: 0,
            input_channels: [1, 2, 3, 4, 5, 6, 7, 8],
            output_enabled: false,
            output_universe: 0,
            output_start: 1,
            output_address: "255.255.255.255".into(),
        }
    }
}

/// Non-blocking Art-Net endpoint.
pub struct ArtNet {
    socket: UdpSocket,
    settings: ArtNetSettings,
    latest_in: [f32; 8],
    sequence: u8,
    buf: Vec<u8>,
}

impl ArtNet {
    /// Bind to port 6454 on all interfaces.
    pub fn open(settings: ArtNetSettings) -> std::io::Result<ArtNet> {
        let socket = UdpSocket::bind(("0.0.0.0", ARTNET_PORT))?;
        socket.set_nonblocking(true)?;
        socket.set_broadcast(true)?;
        Ok(ArtNet {
            socket,
            settings,
            latest_in: [0.0; 8],
            sequence: 1,
            buf: vec![0; 1024],
        })
    }

    pub fn settings(&self) -> &ArtNetSettings {
        &self.settings
    }

    pub fn set_settings(&mut self, s: ArtNetSettings) {
        self.settings = s;
    }

    /// Drain received packets; returns the latest `idmx` values.
    pub fn poll_input(&mut self) -> [f32; 8] {
        while let Ok((n, _)) = self.socket.recv_from(&mut self.buf) {
            if !self.settings.input_enabled {
                continue;
            }
            if let Some((u, data)) = parse_artdmx(&self.buf[..n]) {
                if u == self.settings.input_universe {
                    self.latest_in = idmx_from_universe(data, &self.settings.input_channels);
                }
            }
        }
        self.latest_in
    }

    /// Send `dmx1..8` (once per frame).
    pub fn send_output(&mut self, values: [f32; 8]) {
        if !self.settings.output_enabled {
            return;
        }
        let start = (self.settings.output_start.clamp(1, 505) - 1) as usize;
        let mut data = vec![0u8; start + 8];
        data[start..start + 8].copy_from_slice(&dmx_bytes(values));
        let packet = build_artdmx(self.settings.output_universe, self.sequence, &data);
        self.sequence = self.sequence.wrapping_add(1).max(1);
        let addr: Result<SocketAddr, _> =
            format!("{}:{ARTNET_PORT}", self.settings.output_address).parse();
        if let Ok(addr) = addr {
            let _ = self.socket.send_to(&packet, addr);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn packet_round_trip() {
        let p = build_artdmx(3, 7, &[10, 20, 30]);
        assert_eq!(&p[..8], b"Art-Net\0");
        assert_eq!(p.len(), 18 + 4); // padded to even length
        let (u, data) = parse_artdmx(&p).unwrap();
        assert_eq!((u, &data[..3]), (3, &[10u8, 20, 30][..]));
    }

    #[test]
    fn scaling_matches_flickernoise() {
        assert_eq!(
            dmx_bytes([1.5, -1.0, 0.5, 1.0, 0.0, 0.999, f32::NAN, 0.25]),
            [255, 0, 127, 255, 0, 254, 0, 63]
        );
        let v = idmx_from_universe(&[255, 0, 51], &[1, 2, 3, 600, 1, 1, 1, 1]);
        assert_eq!(v[..4], [1.0, 0.0, 0.2, 0.0]);
    }
}
