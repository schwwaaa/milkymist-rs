//! # mm-live — the live Milkymist runtime
//!
//! Everything between the engine and the app window:
//!
//! * [`runtime`] — the render loop: audio-clocked frames, patch evaluation,
//!   GPU rendering, presentation, mashup, auto-switch, OSD, A/B compare.
//! * [`audio_in`] — live audio capture (cpal) cut into 1/24 s frames.
//! * [`controls`] — patch MIDI bindings with Flickernoise's exact semantics.
//! * [`midi`], [`osc`], [`artnet`] — MIDI, OSC (port 4444), DMX over Art-Net.
//! * [`camera`] — AVFoundation camera on macOS; [`video_source`] — file stand-ins.
//! * [`library`] — preset discovery; [`settings`] — persisted settings.
//!
//! No Tauri dependency: the app supplies a window surface and an
//! [`runtime::Observer`].

pub mod artnet;
pub mod audio_in;
pub mod camera;
pub mod controls;
pub mod global;
pub mod library;
pub mod midi;
pub mod osc;
pub mod params;
pub mod runtime;
pub mod settings;
pub mod smooth;
pub mod video_source;

pub use runtime::{
    new_instance, start, Command, Level, Observer, OutputTarget, RuntimeHandle, Status,
    SurfaceFactory,
};
pub use settings::Settings;
