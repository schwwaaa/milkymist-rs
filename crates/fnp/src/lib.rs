//! # fnp — Flickernoise patch language
//!
//! Parses, compiles and evaluates `.fnp` patches, the preset format of the
//! Milkymist One video synthesizer (a descendant of MilkDrop's `.milk`).
//!
//! ```
//! use fnp::{parse, Program, MathMode, FrameInputs, Mesh};
//!
//! let patch = parse("zoom=1.02\nper_frame=rot = 0.1*sin(time);").unwrap();
//! let mut program = Program::new(patch, MathMode::Pfpu);
//! let frame = program.eval_frame(&FrameInputs { time: 1.0, ..Default::default() });
//! let mut mesh = Mesh::default();
//! program.eval_mesh(&frame, 512, &mut mesh); // 33×33 warp coordinates
//! ```
//!
//! Module map:
//! * [`lexer`] / [`parser`] — source → [`Patch`] (ported from `scanner.re`,
//!   `parser.y`).
//! * [`builtins`] — the system variables and their defaults (`fnp.ids`,
//!   `compiler.c`).
//! * [`math`] — PFPU-faithful arithmetic (`cores/pfpu`, `libfpvm`).
//! * [`program`] — per-frame and per-vertex evaluation (`eval.c`,
//!   `init-pvv.fnp`, `finish-pvv.fnp`).
//!
//! Licensed GPL-3.0-only: a translation of Flickernoise and the Milkymist
//! SoC software by Sébastien Bourdeauducq and contributors.

pub mod builtins;
pub mod lexer;
pub mod math;
pub mod parser;
pub mod program;

pub use builtins::{Pfv, PFV_COUNT};
pub use math::MathMode;
pub use parser::{parse, ParseError, Patch, Style};
pub use program::{FrameInputs, FrameValues, Mesh, Program, MESH_CELLS, MESH_POINTS};
