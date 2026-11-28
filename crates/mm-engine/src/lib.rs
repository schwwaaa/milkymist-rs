//! # mm-engine — the Milkymist feedback engine on wgpu
//!
//! Reproduces the frame pipeline of the Milkymist One (`raster.c` driving
//! the TMU hardware) with integer-exact compute shaders, so it can run at
//! the original 512×512 or at 1024–8192 with the same arithmetic.
//!
//! ```no_run
//! use mm_engine::Session;
//! use mm_audio::AudioFrame;
//!
//! let src = std::fs::read_to_string("presets/Geiss - Tornado.fnp").unwrap();
//! let mut s = Session::new(&src, 512, 640, 480).unwrap();
//! for _ in 0..48 {
//!     s.step(&AudioFrame::silent()); // one 1/24 s frame
//! }
//! let pixels = s.engine().read_screen(); // RGB565, 640×480
//! ```
//!
//! Layers:
//! * [`Session`] — patch + audio analysis + engine; call `step` per frame.
//! * [`Planner`] / [`FramePlan`] — per-frame decisions from `raster.c`.
//! * [`GpuEngine`] — wgpu compute passes (`shaders/*.wgsl`).
//! * [`CpuEngine`] / [`tmu`] / [`pixel`] — CPU reference used as ground truth.

pub mod cpu;
pub mod gpu;
pub mod images;
pub mod osd;
pub mod overlay;
pub mod pixel;
pub mod plan;
pub mod present;
pub mod session;
pub mod tmu;

pub use cpu::CpuEngine;
pub use gpu::{EngineError, GpuEngine};
pub use images::{Picture, Rgb8};
pub use plan::{Aspect, FramePlan, Job, Planner, Source, Target};
pub use present::Presenter;
pub use session::{Session, SessionError};
