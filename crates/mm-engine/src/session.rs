//! A running patch: audio analysis → patch evaluation → plan → GPU.
//!
//! One [`Session::step`] is one Milkymist frame (1/24 s of audio).

use crate::gpu::{EngineError, GpuEngine};
use crate::images::{load_patch_images, Picture};
use crate::plan::{FramePlan, Planner};
use fnp::{FrameInputs, FrameValues, MathMode, Mesh, Program};
use mm_audio::{Analyzer, AudioFrame, FPS};

/// Errors creating a session.
#[derive(Debug)]
pub enum SessionError {
    Patch(fnp::ParseError),
    Engine(EngineError),
}

impl std::fmt::Display for SessionError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            SessionError::Patch(e) => write!(f, "patch error: {e}"),
            SessionError::Engine(e) => write!(f, "{e}"),
        }
    }
}

impl std::error::Error for SessionError {}

/// Patch + analyzer + planner + GPU engine.
pub struct Session {
    program: Program,
    analyzer: Analyzer,
    planner: Planner,
    engine: GpuEngine,
    mesh: Mesh,
    plan: FramePlan,
    frame: u32,
    time: f32,
    last_values: Option<FrameValues>,
}

impl Session {
    /// Compile `patch_source` and create a headless GPU engine.
    pub fn new(
        patch_source: &str,
        texsize: u32,
        out_w: u32,
        out_h: u32,
    ) -> Result<Self, SessionError> {
        let patch = fnp::parse(patch_source).map_err(SessionError::Patch)?;
        let engine = GpuEngine::headless(texsize, out_w, out_h).map_err(SessionError::Engine)?;
        Ok(Self::with_engine(
            Program::new(patch, MathMode::Pfpu),
            engine,
        ))
    }

    /// Load a preset file, its images (relative to the preset's folder) and
    /// create a headless GPU engine. Image load problems are returned as
    /// warnings; the patch still runs without that image.
    pub fn from_file(
        path: &std::path::Path,
        texsize: u32,
        out_w: u32,
        out_h: u32,
    ) -> Result<(Self, Vec<String>), SessionError> {
        let src = std::fs::read(path).map_err(|e| {
            SessionError::Patch(fnp::ParseError {
                line: 0,
                message: format!("{}: {e}", path.display()),
            })
        })?;
        let mut session = Self::new(&String::from_utf8_lossy(&src), texsize, out_w, out_h)?;
        let base = path.parent().unwrap_or(std::path::Path::new("."));
        let (images, warnings) = load_patch_images(session.program.patch(), base);
        session.set_images(&images);
        Ok((session, warnings))
    }

    /// Set the patch's images (0-based slots).
    pub fn set_images(&mut self, images: &[Option<Picture>]) {
        self.planner.set_image_sizes(
            images
                .iter()
                .map(|p| p.as_ref().map(|p| (p.width, p.height)))
                .collect(),
        );
        self.engine.set_images(images);
    }

    /// Provide the camera field for the next frame(s); see
    /// [`Picture::camera_field`].
    pub fn set_video_frame(&mut self, frame: &Picture) {
        self.engine.set_video_frame(frame);
        self.planner.set_video_available(true);
    }

    /// Build a session around an existing program and engine.
    pub fn with_engine(program: Program, engine: GpuEngine) -> Self {
        let mut planner = Planner::new(engine.texsize());
        let (w, h) = engine.output_size();
        planner.set_output(w, h, crate::plan::Aspect::Stretch);
        Session {
            program,
            analyzer: Analyzer::new(),
            planner,
            engine,
            mesh: Mesh::default(),
            plan: FramePlan::default(),
            frame: 0,
            time: 0.0,
            last_values: None,
        }
    }

    /// Advance one frame using this frame's audio.
    pub fn step(&mut self, audio: &AudioFrame) {
        let levels = self.analyzer.analyze(audio);
        let inputs = FrameInputs {
            time: self.time,
            frame: self.frame as f32,
            bass: levels.bass,
            mid: levels.mid,
            treb: levels.treb,
            bass_att: levels.bass_att,
            mid_att: levels.mid_att,
            treb_att: levels.treb_att,
            ..Default::default()
        };
        let values = self.program.eval_frame(&inputs);
        self.program
            .eval_mesh(&values, self.engine.texsize(), &mut self.mesh);
        self.planner
            .plan(&values, &self.mesh, audio, &mut self.plan);
        self.engine.render(&self.plan);
        self.last_values = Some(values);
        self.frame += 1;
        // sampler.c: `time += 1.0/FPS` (double arithmetic, stored as float).
        self.time = (self.time as f64 + 1.0 / FPS as f64) as f32;
    }

    /// The GPU engine (for reading back or presenting frames).
    pub fn engine(&self) -> &GpuEngine {
        &self.engine
    }

    /// The patch program (for MIDI/OSC writes and inspection).
    pub fn program_mut(&mut self) -> &mut Program {
        &mut self.program
    }

    /// Built-in values from the last frame (for UI meters/inspectors).
    pub fn last_values(&self) -> Option<&FrameValues> {
        self.last_values.as_ref()
    }

    /// Plan of the last frame.
    pub fn last_plan(&self) -> &FramePlan {
        &self.plan
    }

    /// Frames rendered so far.
    pub fn frame(&self) -> u32 {
        self.frame
    }
}
