//! # mm-audio — Milkymist audio analysis
//!
//! The Milkymist One recorded stereo audio at 48 kHz and cut it into frames
//! of exactly 2,000 samples. **That is the engine's clock**: one audio frame
//! = one video frame = 1/24 s, and the patch variable `time` advances by
//! exactly 1/24 per frame.
//!
//! For each frame it computed three band energies with fixed-point FIR
//! filters (`flickernoise/src/renderer/analyzer.c`, `sampler.c`):
//!
//! | band | filter | normalised by |
//! |------|--------|---------------|
//! | `bass` | low-pass 150 Hz | 1,200,000 |
//! | `mid`  | band-pass 150–600 Hz | 400,000 |
//! | `treb` | band-pass 600–2,900 Hz | 252,000 |
//!
//! The `*_att` variants are smoothed: `att = 0.6·att + 0.4·value`.
//!
//! The filter history is cleared at the start of every frame, exactly like
//! the original (which re-initialised the analyzer per frame).

use std::path::Path;

/// Sample rate the engine runs at.
pub const SAMPLE_RATE: u32 = 48_000;
/// Video frames per second (fixed by the audio frame size).
pub const FPS: u32 = 24;
/// Stereo sample pairs per frame (`FRD_AUDIO_NSAMPLES`).
pub const FRAME_SAMPLES: usize = (SAMPLE_RATE / FPS) as usize;

const NCOEF: usize = 128;
const DECIMATION: u32 = 8;

/// The three FIR filters, parsed once from the original generated header.
struct Filters {
    bass: [i32; NCOEF],
    mid: [i32; NCOEF],
    treb: [i32; NCOEF],
}

fn filters() -> &'static Filters {
    use std::sync::OnceLock;
    static F: OnceLock<Filters> = OnceLock::new();
    F.get_or_init(|| {
        let text = include_str!("bandfilters.h");
        let mut tables = Vec::new();
        for block in text.split('{').skip(1) {
            let body = block.split('}').next().unwrap_or("");
            let values: Vec<i32> = body
                .split(',')
                .filter_map(|v| v.trim().parse::<i32>().ok())
                .collect();
            tables.push(values);
        }
        let take = |v: &Vec<i32>| -> [i32; NCOEF] {
            v.as_slice().try_into().expect("128 filter coefficients")
        };
        Filters {
            bass: take(&tables[0]),
            mid: take(&tables[1]),
            treb: take(&tables[2]),
        }
    })
}

/// One video frame of audio: [`FRAME_SAMPLES`] interleaved stereo pairs.
#[derive(Clone, Debug)]
pub struct AudioFrame {
    /// `[L0, R0, L1, R1, ...]`, length `2 * FRAME_SAMPLES`.
    pub samples: Vec<i16>,
}

impl AudioFrame {
    /// A silent frame.
    pub fn silent() -> Self {
        AudioFrame {
            samples: vec![0; FRAME_SAMPLES * 2],
        }
    }
}

/// Band levels for one frame, as seen by patches.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Levels {
    pub bass: f32,
    pub mid: f32,
    pub treb: f32,
    pub bass_att: f32,
    pub mid_att: f32,
    pub treb_att: f32,
}

/// Stateful analyzer (holds the `_att` history between frames).
#[derive(Clone, Debug, Default)]
pub struct Analyzer {
    bass_att: f32,
    mid_att: f32,
    treb_att: f32,
}

impl Analyzer {
    pub fn new() -> Self {
        Self::default()
    }

    /// Analyze one frame (`analyze_snd` in sampler.c).
    pub fn analyze(&mut self, frame: &AudioFrame) -> Levels {
        let f = filters();
        let mut last = [0i32; NCOEF * 2];
        let mut sp: usize = NCOEF - 1;
        let mut decimation = 0u32;
        let (mut bass_acc, mut mid_acc, mut treb_acc) = (0i32, 0i32, 0i32);

        for pair in frame.samples.chunks_exact(2) {
            // analyzer_put_sample
            let sample = (pair[0] as i32 + pair[1] as i32) >> 1;
            last[sp] = sample;
            last[sp + NCOEF] = sample;
            decimation += 1;
            if decimation >= DECIMATION {
                let (mut rb, mut rm, mut rt) = (0i32, 0i32, 0i32);
                for i in 0..NCOEF {
                    let s = last[sp + i];
                    rb = rb.wrapping_add(f.bass[i].wrapping_mul(s) >> 15);
                    rm = rm.wrapping_add(f.mid[i].wrapping_mul(s) >> 15);
                    rt = rt.wrapping_add(f.treb[i].wrapping_mul(s) >> 15);
                }
                bass_acc = bass_acc.wrapping_add(rb.wrapping_mul(rb) >> 15);
                mid_acc = mid_acc.wrapping_add(rm.wrapping_mul(rm) >> 15);
                treb_acc = treb_acc.wrapping_add(rt.wrapping_mul(rt) >> 15);
                decimation = 0;
            }
            sp = if sp == 0 { NCOEF - 1 } else { sp - 1 };
        }

        // C computes these in double and stores to float.
        let bass = (bass_acc as f64 / 1_200_000.0) as f32;
        let mid = (mid_acc as f64 / 400_000.0) as f32;
        let treb = (treb_acc as f64 / 252_000.0) as f32;
        self.treb_att = (0.6 * self.treb_att as f64 + 0.4 * treb as f64) as f32;
        self.mid_att = (0.6 * self.mid_att as f64 + 0.4 * mid as f64) as f32;
        self.bass_att = (0.6 * self.bass_att as f64 + 0.4 * bass as f64) as f32;
        Levels {
            bass,
            mid,
            treb,
            bass_att: self.bass_att,
            mid_att: self.mid_att,
            treb_att: self.treb_att,
        }
    }
}

/// Errors from loading audio files.
#[derive(Debug)]
pub enum AudioError {
    Wav(hound::Error),
    Unsupported(String),
}

impl std::fmt::Display for AudioError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            AudioError::Wav(e) => write!(f, "WAV error: {e}"),
            AudioError::Unsupported(s) => write!(f, "unsupported audio: {s}"),
        }
    }
}

impl std::error::Error for AudioError {}

impl From<hound::Error> for AudioError {
    fn from(e: hound::Error) -> Self {
        AudioError::Wav(e)
    }
}

/// A whole clip converted to 48 kHz interleaved stereo `i16`.
#[derive(Clone, Debug)]
pub struct Clip {
    pub samples: Vec<i16>,
}

impl Clip {
    /// Load a WAV file (8/16/24/32-bit integer or 32-bit float, mono or
    /// stereo, any rate). Other rates are resampled to 48 kHz with linear
    /// interpolation; extra channels beyond two are dropped.
    pub fn load_wav(path: &Path) -> Result<Clip, AudioError> {
        let mut reader = hound::WavReader::open(path)?;
        let spec = reader.spec();
        let channels = spec.channels as usize;
        if channels == 0 {
            return Err(AudioError::Unsupported("zero channels".into()));
        }
        let raw: Vec<f32> = match spec.sample_format {
            hound::SampleFormat::Float => reader.samples::<f32>().collect::<Result<_, _>>()?,
            hound::SampleFormat::Int => {
                let scale = 1.0 / (1u64 << (spec.bits_per_sample - 1)) as f32;
                reader
                    .samples::<i32>()
                    .map(|s| s.map(|v| v as f32 * scale))
                    .collect::<Result<_, _>>()?
            }
        };
        let frames = raw.len() / channels;
        let stereo: Vec<[f32; 2]> = (0..frames)
            .map(|i| {
                let l = raw[i * channels];
                let r = if channels > 1 {
                    raw[i * channels + 1]
                } else {
                    l
                };
                [l, r]
            })
            .collect();
        Ok(Clip::from_stereo_f32(&stereo, spec.sample_rate))
    }

    /// Build from float stereo pairs at any sample rate.
    pub fn from_stereo_f32(pairs: &[[f32; 2]], rate: u32) -> Clip {
        let to_i16 = |v: f32| (v.clamp(-1.0, 1.0) * 32767.0).round() as i16;
        let out_len = if rate == SAMPLE_RATE {
            pairs.len()
        } else {
            (pairs.len() as u64 * SAMPLE_RATE as u64 / rate.max(1) as u64) as usize
        };
        let mut samples = Vec::with_capacity(out_len * 2);
        for i in 0..out_len {
            let [l, r] = if rate == SAMPLE_RATE {
                pairs[i]
            } else {
                let pos = i as f64 * rate as f64 / SAMPLE_RATE as f64;
                let i0 = (pos as usize).min(pairs.len() - 1);
                let i1 = (i0 + 1).min(pairs.len() - 1);
                let t = (pos - i0 as f64) as f32;
                [
                    pairs[i0][0] + (pairs[i1][0] - pairs[i0][0]) * t,
                    pairs[i0][1] + (pairs[i1][1] - pairs[i0][1]) * t,
                ]
            };
            samples.push(to_i16(l));
            samples.push(to_i16(r));
        }
        Clip { samples }
    }

    /// A deterministic built-in test signal (a pulsing 55 Hz bass line, an
    /// 880 Hz tone and a little noise) for demos and tests without audio.
    pub fn test_signal(seconds: f32) -> Clip {
        let n = (seconds * SAMPLE_RATE as f32) as usize;
        let mut seed = 0x1234_5678u32;
        let mut samples = Vec::with_capacity(n * 2);
        for i in 0..n {
            let t = i as f32 / SAMPLE_RATE as f32;
            let pulse = if (t * 2.0).fract() < 0.25 { 1.0 } else { 0.3 };
            seed = seed.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
            let noise = ((seed >> 16) as f32 / 65536.0 - 0.5) * 3000.0;
            let tau = std::f32::consts::TAU;
            let v =
                14000.0 * pulse * (tau * 55.0 * t).sin() + 5000.0 * (tau * 880.0 * t).sin() + noise;
            let r = v * 0.8 + 2000.0 * (tau * 330.0 * t).sin();
            samples.push(v.clamp(-32768.0, 32767.0) as i16);
            samples.push(r.clamp(-32768.0, 32767.0) as i16);
        }
        Clip { samples }
    }

    /// Number of whole video frames in the clip.
    pub fn frame_count(&self) -> usize {
        self.samples.len() / (FRAME_SAMPLES * 2)
    }

    /// The `n`-th video frame of audio (silence past the end).
    pub fn frame(&self, n: usize) -> AudioFrame {
        let start = n * FRAME_SAMPLES * 2;
        let mut samples = vec![0i16; FRAME_SAMPLES * 2];
        if start < self.samples.len() {
            let end = (start + FRAME_SAMPLES * 2).min(self.samples.len());
            samples[..end - start].copy_from_slice(&self.samples[start..end]);
        }
        AudioFrame { samples }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sine(freq: f32, amp: f32) -> AudioFrame {
        let samples = (0..FRAME_SAMPLES)
            .flat_map(|i| {
                let v = (amp * (std::f32::consts::TAU * freq * i as f32 / SAMPLE_RATE as f32).sin())
                    as i16;
                [v, v]
            })
            .collect();
        AudioFrame { samples }
    }

    #[test]
    fn filter_tables_load() {
        let f = filters();
        assert_eq!(f.bass.len(), 128);
        assert!(f.bass.iter().any(|&c| c != 0));
    }

    #[test]
    fn bands_respond_to_their_frequencies() {
        let low = Analyzer::new().analyze(&sine(60.0, 12000.0));
        let high = Analyzer::new().analyze(&sine(1500.0, 12000.0));
        assert!(low.bass > low.treb * 10.0, "{low:?}");
        assert!(high.treb > high.bass * 10.0, "{high:?}");
    }

    #[test]
    fn silence_is_zero_and_att_smooths() {
        let mut a = Analyzer::new();
        assert_eq!(a.analyze(&AudioFrame::silent()).bass, 0.0);
        let l1 = a.analyze(&sine(60.0, 12000.0));
        assert!((l1.bass_att - 0.4 * l1.bass).abs() < 1e-6);
    }
}
