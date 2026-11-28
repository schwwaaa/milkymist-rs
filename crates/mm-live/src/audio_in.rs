//! Live audio input via `cpal` (CoreAudio on macOS).
//!
//! The Milkymist's frame clock *is* its audio: one video frame per 2,000
//! stereo samples at 48 kHz. We keep that. The capture callback converts
//! whatever the device delivers (any sample format, rate and channel count)
//! to 48 kHz stereo `i16` and sends chunks to the runtime, which cuts them
//! into 2,000-sample frames ([`FrameAssembler`]). When no audio arrives, the
//! runtime falls back to a 24 Hz timer with silence.
//!
//! macOS asks for microphone permission the first time a stream opens; the
//! app bundle declares `NSMicrophoneUsageDescription` for that prompt.

use cpal::traits::{DeviceTrait, HostTrait, StreamTrait};
use mm_audio::{AudioFrame, FRAME_SAMPLES, SAMPLE_RATE};
use std::sync::mpsc::{channel, Receiver, Sender};
use std::thread::JoinHandle;

/// Names of available input devices, default first.
pub fn list_devices() -> Vec<String> {
    let host = cpal::default_host();
    let default = host.default_input_device().and_then(|d| d.name().ok());
    let mut names: Vec<String> = host
        .input_devices()
        .map(|it| it.filter_map(|d| d.name().ok()).collect())
        .unwrap_or_default();
    if let Some(d) = default {
        names.retain(|n| *n != d);
        names.insert(0, d);
    }
    names
}

/// Linear resampler to 48 kHz stereo, keeping state between callbacks.
struct Resampler {
    ratio: f64,
    pos: f64,
    prev: [f32; 2],
    gain: f32,
}

impl Resampler {
    fn new(rate: u32, gain: f32) -> Self {
        Resampler {
            ratio: rate as f64 / SAMPLE_RATE as f64,
            pos: 0.0,
            prev: [0.0; 2],
            gain,
        }
    }

    /// `frames`: interleaved stereo f32 at the device rate.
    fn process(&mut self, frames: &[[f32; 2]], out: &mut Vec<i16>) {
        let to_i16 = |v: f32| (v * 32767.0).clamp(-32768.0, 32767.0) as i16;
        for cur in frames {
            // Emit output samples that fall between prev and cur.
            while self.pos < 1.0 {
                let t = self.pos as f32;
                for (p, c) in self.prev.iter().zip(cur) {
                    out.push(to_i16((p + (c - p) * t) * self.gain));
                }
                self.pos += self.ratio;
            }
            self.pos -= 1.0;
            self.prev = *cur;
        }
    }
}

/// Cuts a stream of 48 kHz stereo samples into Milkymist frames.
///
/// Stays live: if more than one frame of audio is waiting (the renderer
/// took longer than 1/24 s), the older frames are skipped so the picture
/// never falls behind the sound and latency cannot build up over time.
#[derive(Default)]
pub struct FrameAssembler {
    pending: Vec<i16>,
    /// Frames of audio skipped because rendering fell behind.
    pub skipped: u64,
}

impl FrameAssembler {
    pub fn push(&mut self, samples: &[i16]) {
        self.pending.extend_from_slice(samples);
    }

    /// Next complete frame, if any. If two or more frames are waiting, all
    /// but the newest complete one are skipped.
    pub fn next_frame(&mut self) -> Option<AudioFrame> {
        let n = FRAME_SAMPLES * 2;
        let waiting = self.pending.len() / n;
        if waiting >= 2 {
            self.pending.drain(..(waiting - 1) * n);
            self.skipped += (waiting - 1) as u64;
        }
        if self.pending.len() < n {
            return None;
        }
        let samples: Vec<i16> = self.pending.drain(..n).collect();
        Some(AudioFrame { samples })
    }
}

/// A running capture; dropping it stops the stream.
pub struct AudioInput {
    stop: Option<Sender<()>>,
    thread: Option<JoinHandle<()>>,
    name: String,
}

impl AudioInput {
    /// Open `device` (or the default input) and stream chunks to the
    /// returned receiver. `gain` scales the signal (1.0 = unchanged).
    pub fn open(
        device: Option<&str>,
        gain: f32,
    ) -> Result<(AudioInput, Receiver<Vec<i16>>), String> {
        let (tx, rx) = channel::<Vec<i16>>();
        let (stop_tx, stop_rx) = channel::<()>();
        let (ready_tx, ready_rx) = channel::<Result<String, String>>();
        let wanted = device.map(str::to_string);
        // cpal streams are not Send on every platform, so the stream lives on
        // its own thread until asked to stop.
        let thread = std::thread::Builder::new()
            .name("audio-input".into())
            .spawn(move || {
                let host = cpal::default_host();
                let dev = match &wanted {
                    Some(name) => host
                        .input_devices()
                        .ok()
                        .and_then(|mut it| it.find(|d| d.name().ok().as_deref() == Some(name))),
                    None => host.default_input_device(),
                };
                let Some(dev) = dev else {
                    let _ = ready_tx.send(Err("audio input device not found".into()));
                    return;
                };
                let name = dev.name().unwrap_or_else(|_| "unknown".into());
                let config = match dev.default_input_config() {
                    Ok(c) => c,
                    Err(e) => {
                        let _ = ready_tx.send(Err(e.to_string()));
                        return;
                    }
                };
                let channels = config.channels() as usize;
                let rate = config.sample_rate().0;
                let format = config.sample_format();
                let stream_config: cpal::StreamConfig = config.into();
                let err_fn = |e| eprintln!("audio input error: {e}");
                let mut resampler = Resampler::new(rate, gain);
                let mut scratch: Vec<[f32; 2]> = Vec::new();
                let mut handle = move |data: &mut dyn Iterator<Item = f32>| {
                    scratch.clear();
                    let mut frame = [0.0f32; 2];
                    let mut i = 0;
                    for v in data {
                        if i < 2 {
                            frame[i] = v;
                        }
                        i += 1;
                        if i == channels {
                            if channels == 1 {
                                frame[1] = frame[0];
                            }
                            scratch.push(frame);
                            i = 0;
                        }
                    }
                    let mut out = Vec::with_capacity(scratch.len() * 2 + 4);
                    resampler.process(&scratch, &mut out);
                    let _ = tx.send(out);
                };
                let stream = match format {
                    cpal::SampleFormat::F32 => dev.build_input_stream(
                        &stream_config,
                        move |d: &[f32], _: &_| handle(&mut d.iter().copied()),
                        err_fn,
                        None,
                    ),
                    cpal::SampleFormat::I16 => dev.build_input_stream(
                        &stream_config,
                        move |d: &[i16], _: &_| handle(&mut d.iter().map(|&s| s as f32 / 32768.0)),
                        err_fn,
                        None,
                    ),
                    cpal::SampleFormat::I32 => dev.build_input_stream(
                        &stream_config,
                        move |d: &[i32], _: &_| {
                            handle(&mut d.iter().map(|&s| s as f32 / 2147483648.0))
                        },
                        err_fn,
                        None,
                    ),
                    cpal::SampleFormat::U16 => dev.build_input_stream(
                        &stream_config,
                        move |d: &[u16], _: &_| {
                            handle(&mut d.iter().map(|&s| (s as f32 - 32768.0) / 32768.0))
                        },
                        err_fn,
                        None,
                    ),
                    other => {
                        let _ = ready_tx.send(Err(format!("unsupported sample format {other:?}")));
                        return;
                    }
                };
                let stream = match stream {
                    Ok(s) => s,
                    Err(e) => {
                        let _ = ready_tx.send(Err(e.to_string()));
                        return;
                    }
                };
                if let Err(e) = stream.play() {
                    let _ = ready_tx.send(Err(e.to_string()));
                    return;
                }
                let _ = ready_tx.send(Ok(name));
                let _ = stop_rx.recv(); // park until stopped
                drop(stream);
            })
            .map_err(|e| e.to_string())?;
        match ready_rx.recv() {
            Ok(Ok(name)) => Ok((
                AudioInput {
                    stop: Some(stop_tx),
                    thread: Some(thread),
                    name,
                },
                rx,
            )),
            Ok(Err(e)) => Err(e),
            Err(_) => Err("audio thread exited".into()),
        }
    }

    /// Device name.
    pub fn name(&self) -> &str {
        &self.name
    }
}

impl Drop for AudioInput {
    fn drop(&mut self) {
        if let Some(s) = self.stop.take() {
            let _ = s.send(());
        }
        if let Some(t) = self.thread.take() {
            let _ = t.join();
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn resampler_keeps_48k_unchanged_and_converts_44k() {
        let input: Vec<[f32; 2]> = (0..4800).map(|i| [(i as f32 / 4800.0), 0.0]).collect();
        let mut out = Vec::new();
        Resampler::new(48_000, 1.0).process(&input, &mut out);
        assert_eq!(out.len(), 4800 * 2);
        let mut out = Vec::new();
        Resampler::new(44_100, 1.0).process(&input[..4410], &mut out);
        assert!((out.len() as i32 / 2 - 4800).abs() <= 1, "{}", out.len());
    }

    #[test]
    fn assembler_cuts_2000_sample_frames() {
        let mut a = FrameAssembler::default();
        a.push(&vec![1i16; 3000 * 2]);
        let f = a.next_frame().unwrap();
        assert_eq!(f.samples.len(), FRAME_SAMPLES * 2);
        assert!(a.next_frame().is_none());
        a.push(&vec![1i16; 1000 * 2]);
        assert!(a.next_frame().is_some());
    }

    #[test]
    fn backlog_never_builds_up() {
        let mut a = FrameAssembler::default();
        // The renderer stalled for ~10 frames: only the newest is rendered.
        let mut samples = Vec::new();
        for f in 0..10i16 {
            samples.extend(std::iter::repeat_n(f, FRAME_SAMPLES * 2));
        }
        a.push(&samples);
        let frame = a.next_frame().unwrap();
        assert!(frame.samples.iter().all(|&s| s == 9));
        assert_eq!(a.skipped, 9);
        assert!(a.next_frame().is_none());
    }
}
