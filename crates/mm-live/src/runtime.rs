//! The live render loop.
//!
//! One thread owns the GPU, the patches and every input. Each iteration is
//! one Milkymist frame:
//!
//! 1. **Clock.** Wait for 2,000 samples of live audio (1/24 s). With no
//!    audio input, a 24 Hz timer supplies silent frames instead.
//! 2. **Inputs.** Apply UI commands, MIDI, OSC and Art-Net.
//! 3. **Patch.** Pick the patch (mashup: a different one each frame),
//!    analyse audio, run per-frame and per-vertex equations.
//! 4. **Render.** Plan and render on the GPU; in compare mode, a second
//!    engine renders the same frame at 512² for the left half.
//! 5. **Present** to the output window, send DMX, and every few frames
//!    report status and variable values to the UI.
//!
//! The runtime knows nothing about Tauri: the app passes a surface factory
//! and an [`Observer`].

use crate::artnet::ArtNet;
use crate::audio_in::{AudioInput, FrameAssembler};
use crate::camera::Camera;
use crate::controls::{midi_map, MidiMapRow, MidiState, PatchControls};
use crate::global::{osc_to_7bit, Effect, GlobalControls, GlobalRow, CONTROLS};
use crate::library::display_name;
use crate::midi::{MidiEvent, MidiInputs, OSC_PORT_INDEX};
use crate::osc::{OscEvent, OscListener};
use crate::params::{ParamRow, PresetParams, PARAMS};
use crate::settings::Settings;
use crate::smooth::{neutral_mesh, scale_mesh, AudioWindow};
use crate::video_source::VideoSource;
use fnp::{FrameInputs, FrameValues, MathMode, Mesh, Pfv, Program};
use mm_audio::{Analyzer, AudioFrame, FPS};
use mm_engine::images::load_patch_images;
use mm_engine::osd::osd_picture;
use mm_engine::pixel::Depth;
use mm_engine::plan::deep_decay;
use mm_engine::{Aspect, FramePlan, GpuEngine, Picture, Planner, Presenter};
use serde::Serialize;
use std::path::PathBuf;
use std::sync::mpsc::{channel, Receiver, RecvTimeoutError, Sender, TryRecvError};
use std::sync::Arc;
use std::time::{Duration, Instant};

/// Requests from the UI.
#[derive(Debug)]
pub enum Command {
    /// Play one preset file (leaves mashup mode).
    Load(PathBuf),
    /// Play patch source text (from the editor). Images resolve against `base_dir`.
    LoadSource {
        name: String,
        source: String,
        base_dir: PathBuf,
    },
    /// The list used by next/previous, auto-switch, OSC `/patch` and MIDI program change.
    SetPlaylist(Vec<PathBuf>),
    Next,
    Previous,
    /// Play entry `n` of the playlist.
    Select(usize),
    /// Alternate between these presets frame by frame.
    Mashup(Vec<PathBuf>),
    /// Show text on the on-screen display.
    Osd(String),
    /// Apply new settings (only what changed is reopened).
    Settings(Box<Settings>),
    /// The output window changed size (physical pixels).
    Resize(u32, u32),
    /// Black output while true (rendering continues).
    Blackout(bool),
    /// Close and reopen MIDI ports (after plugging in a device).
    RescanMidi,
    /// Set preset parameter (index into `params::PARAMS`) to a knob position 0–1.
    SetParam(usize, f32),
    /// All preset parameters back to the preset's own values.
    ResetParams,
    Shutdown,
}

/// Message severity for [`Observer::message`].
#[derive(Clone, Copy, Debug, Serialize, PartialEq, Eq)]
#[serde(rename_all = "lowercase")]
pub enum Level {
    Info,
    Warning,
    Error,
}

/// Snapshot for the UI (sent a few times per second).
#[derive(Clone, Debug, Default, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct Status {
    pub gpu: String,
    pub fps: f32,
    /// Average time per frame spent working (equations, GPU submit, present),
    /// excluding waiting for audio. Must stay under 41.7 ms for 24 fps.
    pub work_ms: f32,
    /// Time one displayed frame may take: 41.7 ms exact, 1000/fps smooth.
    pub budget_ms: f32,
    /// "exact" or "smooth".
    pub mode: String,
    /// Audio frames skipped since start because rendering fell behind.
    pub audio_skipped: u64,
    pub frame: u32,
    /// Preset names playing (more than one in mashup mode).
    pub presets: Vec<String>,
    pub playlist_index: Option<usize>,
    pub playlist_len: usize,
    pub texsize: u32,
    pub output: (u32, u32),
    pub bass: f32,
    pub mid: f32,
    pub treb: f32,
    pub bass_att: f32,
    pub mid_att: f32,
    pub treb_att: f32,
    pub audio: String,
    pub midi_ports: Vec<String>,
    pub osc: String,
    pub artnet: String,
    pub video: String,
    pub blackout: bool,
    pub controls: usize,
    /// Every MIDI control the playing preset(s) declare.
    pub midi_map: Vec<MidiMapLive>,
    /// Global controls (work on every preset) and their last values.
    pub global: Vec<GlobalRow>,
    /// Every built-in parameter of the playing preset.
    pub params: Vec<ParamRow>,
    /// MIDI channel of the parameters (0 = off).
    pub param_channel: u8,
}

/// Receives runtime output. Called from the render thread: keep it cheap.
pub trait Observer: Send + 'static {
    fn status(&self, status: &Status);
    /// Per-frame variable values of the current patch: (name, value).
    fn inspector(&self, rows: &[(String, f32)]);
    fn message(&self, level: Level, text: &str);
    /// MIDI and OSC messages received this frame, with where each one went.
    fn midi(&self, events: &[MidiMonitorEntry]);
    /// Settings changed by a MIDI/OSC control (save them, update the UI).
    fn settings_changed(&self, settings: &Settings);
}

/// One incoming MIDI message, for the MIDI monitor.
#[derive(Clone, Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct MidiMonitorEntry {
    /// Input port name, or "OSC /midi".
    pub port: String,
    /// "CC", "Note on", "Note off", "Program", "Pitch bend" or "Other".
    pub kind: String,
    /// 1–16 (0 for system messages).
    pub channel: u8,
    /// CC, note or program number.
    pub number: Option<u16>,
    /// CC value, velocity or pitch-bend value.
    pub value: Option<u16>,
    /// OSC arguments as text (OSC messages only).
    pub args: Option<String>,
    /// What it did, e.g. "fader1 → whirl", or "not used by this preset".
    pub routed: String,
    /// True when it changed something.
    pub used: bool,
}

/// One row of the playing preset's MIDI map, with the live value.
#[derive(Clone, Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct MidiMapLive {
    pub preset: String,
    #[serde(flatten)]
    pub row: MidiMapRow,
    /// Current value of the bound variable.
    pub value: Option<f32>,
}

/// Creates a window surface. The app runs this on its UI thread (macOS
/// requires Metal layers to be created there). Called again if the surface
/// is lost.
pub type SurfaceFactory =
    Box<dyn Fn(&wgpu::Instance) -> Result<wgpu::Surface<'static>, String> + Send>;

/// The wgpu instance the app should create its first surface with.
pub fn new_instance() -> wgpu::Instance {
    wgpu::Instance::new(wgpu::InstanceDescriptor {
        backends: wgpu::Backends::PRIMARY,
        ..wgpu::InstanceDescriptor::new_without_display_handle()
    })
}

/// Handle to the running loop.
#[derive(Clone)]
pub struct RuntimeHandle {
    tx: Sender<Command>,
}

impl RuntimeHandle {
    pub fn send(&self, c: Command) {
        let _ = self.tx.send(c);
    }
}

/// One loaded patch.
struct Slot {
    name: String,
    path: Option<PathBuf>,
    source: String,
    base_dir: PathBuf,
    program: Program,
    controls: PatchControls,
    images: Vec<Option<Picture>>,
    /// The preset's MIDI CC list.
    map: Vec<MidiMapRow>,
    /// Knob settings of its built-in parameters.
    params: PresetParams,
    /// Values of the last frame this preset rendered.
    last_values: Option<fnp::FrameValues>,
}

struct Gpu {
    instance: wgpu::Instance,
    adapter: wgpu::Adapter,
    device: Arc<wgpu::Device>,
    queue: Arc<wgpu::Queue>,
    presenter: Presenter,
    factory: SurfaceFactory,
    /// Uncaptured GPU errors since the last check.
    errors: Arc<std::sync::Mutex<Vec<String>>>,
}

const DMX: [Pfv; 8] = [
    Pfv::Dmx1,
    Pfv::Dmx2,
    Pfv::Dmx3,
    Pfv::Dmx4,
    Pfv::Dmx5,
    Pfv::Dmx6,
    Pfv::Dmx7,
    Pfv::Dmx8,
];

/// Smooth mode's frame-rate cap: `render.fps` (0 = follow the display).
/// The wait is 3 % short so that on a display of that rate the vertical
/// sync, not this timer, sets the pace (no beating between two clocks).
fn period_cap(s: &Settings) -> Option<Duration> {
    (s.render.fps > 0).then(|| Duration::from_secs_f64(0.97 / s.render.fps.clamp(24, 240) as f64))
}

/// A render engine with its planner and mesh buffer.
struct Lane {
    engine: GpuEngine,
    planner: Planner,
    plan: FramePlan,
    mesh: Mesh,
    /// Smooth mode: `plan` is the next tick (not drawn yet), `shown` the
    /// last one drawn; `neutral` is the grid motion is measured from and
    /// `between` the in-between mesh.
    shown: FramePlan,
    neutral: Vec<[i32; 2]>,
    between: Vec<[i32; 2]>,
}

/// Smooth-mode clock (see `smooth.rs`).
struct SmoothState {
    /// How far the display is from the last drawn tick to the next, 0..1.
    phase: f32,
    tick: u32,
    last_frame: Instant,
    window: AudioWindow,
    /// The next tick's decay, if one is waiting to be drawn.
    pending: Option<f32>,
    levels: mm_audio::Levels,
}

impl SmoothState {
    fn new() -> SmoothState {
        SmoothState {
            phase: 0.0,
            tick: 0,
            last_frame: Instant::now(),
            window: AudioWindow::default(),
            pending: None,
            levels: mm_audio::Levels::default(),
        }
    }
}

/// Position of `path` in `list`: exact match, else the same file name (the
/// same preset seen through another folder, e.g. a bundled copy).
fn find_in(list: &[PathBuf], path: &std::path::Path) -> Option<usize> {
    list.iter()
        .position(|p| p == path)
        .or_else(|| list.iter().position(|p| p.file_name() == path.file_name()))
}

fn param_rows(s: &Slot) -> Vec<ParamRow> {
    let written = &s.program.patch().initial;
    PARAMS
        .iter()
        .enumerate()
        .map(|(i, d)| {
            let info = &s.params.info[i];
            ParamRow {
                number: i + 1,
                name: d.pfv.name().to_string(),
                osc: crate::params::osc_address(d.pfv),
                help: d.help.to_string(),
                min: d.min,
                max: d.max,
                written_value: s.program.written_base(d.pfv),
                value: s
                    .last_values
                    .as_ref()
                    .map_or(written[d.pfv.index()], |v| v.get(d.pfv)),
                mode: info.mode,
                written: info.written,
                computed: info.computed,
                per_vertex: info.per_vertex,
                touched: s.params.set[i].is_some(),
            }
        })
        .collect()
}

/// Input gain, applied per frame so it can change live without
/// reopening the audio device.
fn apply_gain(mut a: AudioFrame, gain: f32) -> AudioFrame {
    if (gain - 1.0).abs() > 1e-4 {
        for s in &mut a.samples {
            *s = (*s as f32 * gain).clamp(-32768.0, 32767.0) as i16;
        }
    }
    a
}

fn parse_math(s: &str) -> MathMode {
    if s == "ieee" {
        MathMode::Ieee
    } else {
        MathMode::Pfpu
    }
}

fn parse_aspect(s: &str) -> Aspect {
    match s {
        "fit" => Aspect::Fit43,
        "fill" => Aspect::Fill43,
        _ => Aspect::Stretch,
    }
}

/// Where the runtime draws: the app's output window.
pub struct OutputTarget {
    /// Created with [`new_instance`].
    pub instance: wgpu::Instance,
    /// The window's first surface, created on the UI thread.
    pub surface: wgpu::Surface<'static>,
    /// Recreates the surface if it is lost.
    pub factory: SurfaceFactory,
    /// Window size in physical pixels.
    pub size: (u32, u32),
}

/// Start the render loop. Returns once the GPU is ready (or failed).
pub fn start(
    output: OutputTarget,
    settings: Settings,
    playlist: Vec<PathBuf>,
    first: Option<PathBuf>,
    observer: Box<dyn Observer>,
) -> Result<RuntimeHandle, String> {
    let OutputTarget {
        instance,
        surface,
        factory,
        size,
    } = output;
    let (tx, rx) = channel();
    let (ready_tx, ready_rx) = channel();
    std::thread::Builder::new()
        .name("milkymist-render".into())
        .spawn(move || {
            let gpu = match init_gpu(instance, surface, factory, size) {
                Ok(g) => g,
                Err(e) => {
                    let _ = ready_tx.send(Err(e));
                    return;
                }
            };
            let mut rt = match Runtime::new(gpu, size, settings, playlist, observer) {
                Ok(r) => r,
                Err(e) => {
                    let _ = ready_tx.send(Err(e));
                    return;
                }
            };
            let _ = ready_tx.send(Ok(()));
            if let Some(p) = first {
                rt.load_path(&p, true);
            }
            // A crash in the render loop must never leave a frozen, grey
            // output window without a word: report it, and if it happened
            // in smooth mode, carry on in exact mode.
            loop {
                let result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| rt.run(&rx)));
                let Err(panic) = result else { break };
                let msg = panic
                    .downcast_ref::<String>()
                    .cloned()
                    .or_else(|| panic.downcast_ref::<&str>().map(|s| s.to_string()))
                    .unwrap_or_else(|| "unknown error".into());
                if !rt.fall_back_to_exact(&format!("render loop stopped: {msg}")) {
                    rt.error(&format!("render loop stopped: {msg}"));
                    break;
                }
            }
        })
        .map_err(|e| e.to_string())?;
    ready_rx
        .recv()
        .map_err(|_| "render thread exited".to_string())??;
    Ok(RuntimeHandle { tx })
}

fn init_gpu(
    instance: wgpu::Instance,
    surface: wgpu::Surface<'static>,
    factory: SurfaceFactory,
    size: (u32, u32),
) -> Result<Gpu, String> {
    let adapter = pollster::block_on(instance.request_adapter(&wgpu::RequestAdapterOptions {
        power_preference: wgpu::PowerPreference::HighPerformance,
        compatible_surface: Some(&surface),
        force_fallback_adapter: false,
    }))
    .map_err(|e| format!("no compatible GPU: {e}"))?;
    let (device, queue) =
        pollster::block_on(GpuEngine::request_device(&adapter)).map_err(|e| e.to_string())?;
    // GPU validation errors would otherwise panic the render thread and
    // freeze the output window. Collect them; the loop reports them.
    let errors: Arc<std::sync::Mutex<Vec<String>>> = Arc::default();
    let sink = errors.clone();
    device.on_uncaptured_error(Arc::new(move |e: wgpu::Error| {
        eprintln!("[GPU error] {e}");
        if let Ok(mut v) = sink.lock() {
            if v.len() < 8 {
                v.push(e.to_string());
            }
        }
    }));
    let presenter =
        Presenter::new(&device, &adapter, surface, size.0, size.1).map_err(|e| e.to_string())?;
    Ok(Gpu {
        instance,
        adapter,
        device: Arc::new(device),
        queue: Arc::new(queue),
        presenter,
        factory,
        errors,
    })
}

struct Runtime {
    gpu: Gpu,
    settings: Settings,
    size: (u32, u32),
    main: Lane,
    compare: Option<Lane>,
    slots: Vec<Slot>,
    playlist: Vec<PathBuf>,
    playlist_index: Option<usize>,
    analyzer: Analyzer,
    midi_state: MidiState,
    observer: Box<dyn Observer>,
    // inputs
    audio: Option<(AudioInput, Receiver<Vec<i16>>)>,
    assembler: FrameAssembler,
    midi: Option<MidiInputs>,
    midi_rx: Receiver<(usize, MidiEvent)>,
    midi_tx: Sender<(usize, MidiEvent)>,
    midi_batch: Vec<MidiMonitorEntry>,
    global: GlobalControls,
    osc: Option<OscListener>,
    osc_vars: [f32; 4],
    artnet: Option<ArtNet>,
    camera: Option<Camera>,
    camera_seq: u64,
    /// Whether a camera or video file is on, and its latest frame: a new
    /// engine (feedback size, mode or A/B changed) must get both again.
    video_available: bool,
    last_video: Option<Picture>,
    video_file: Option<VideoSource>,
    video_label: String,
    // state
    frame: u32,
    time: f32,
    blackout: bool,
    last_switch: Instant,
    fps: f32,
    fps_window: (Instant, u32),
    /// Time spent per frame on everything but waiting (sum, count).
    work_window: (Duration, u32),
    work_ms: f32,
    rng: u64,
    /// Some = smooth mode (see `smooth.rs`); None = exact 24 fps.
    smooth: Option<SmoothState>,
}

impl Runtime {
    fn new(
        gpu: Gpu,
        size: (u32, u32),
        settings: Settings,
        playlist: Vec<PathBuf>,
        observer: Box<dyn Observer>,
    ) -> Result<Runtime, String> {
        let main = Self::make_lane(&gpu, settings.render.texsize, size, &settings)?;
        let (midi_tx, midi_rx) = channel();
        let mut rt = Runtime {
            gpu,
            settings: Settings::default(),
            size,
            main,
            compare: None,
            slots: Vec::new(),
            playlist,
            playlist_index: None,
            analyzer: Analyzer::new(),
            midi_state: MidiState::default(),
            observer,
            audio: None,
            assembler: FrameAssembler::default(),
            midi: None,
            midi_rx,
            midi_tx,
            midi_batch: Vec::new(),
            global: GlobalControls::new(),
            osc: None,
            osc_vars: [0.0; 4],
            artnet: None,
            camera: None,
            camera_seq: 0,
            video_available: false,
            last_video: None,
            video_file: None,
            video_label: "off".into(),
            frame: 0,
            time: 0.0,
            blackout: false,
            last_switch: Instant::now(),
            fps: 0.0,
            fps_window: (Instant::now(), 0),
            work_window: (Duration::ZERO, 0),
            work_ms: 0.0,
            rng: 0x9e37_79b9_7f4a_7c15,
            smooth: None,
        };
        rt.apply_settings(settings, true);
        Ok(rt)
    }

    fn make_lane(gpu: &Gpu, texsize: u32, size: (u32, u32), s: &Settings) -> Result<Lane, String> {
        let smooth = s.render.mode == "smooth";
        let depth = if smooth { Depth::Deep30 } else { Depth::Rgb565 };
        let mut engine = GpuEngine::with_device_depth(
            gpu.device.clone(),
            gpu.queue.clone(),
            texsize,
            size.0,
            size.1,
            depth,
        )
        .map_err(|e| e.to_string())?;
        engine.set_adapter_info(gpu.adapter.get_info());
        let mut planner = Planner::new(texsize);
        planner.set_output(size.0, size.1, parse_aspect(&s.render.aspect));
        planner.set_soften(s.render.soften);
        planner.set_depth(depth);
        Ok(Lane {
            engine,
            planner,
            plan: FramePlan::default(),
            mesh: Mesh::default(),
            shown: FramePlan::default(),
            neutral: if smooth {
                neutral_mesh(texsize).points
            } else {
                Vec::new()
            },
            between: Vec::new(),
        })
    }

    /// After a failure in smooth mode: tell the user why and switch to
    /// exact mode. Returns false if already in exact mode.
    fn fall_back_to_exact(&mut self, why: &str) -> bool {
        if self.smooth.is_none() {
            return false;
        }
        self.error(&format!(
            "Smooth mode failed on this computer — {why}. Switched to Exact (24 fps). \
             Please send this message to the developer."
        ));
        let mut s = self.settings.clone();
        s.render.mode = "exact".into();
        self.apply_settings(s, false);
        self.observer.settings_changed(&self.settings);
        true
    }

    fn info(&self, t: &str) {
        self.observer.message(Level::Info, t);
    }
    fn warn(&self, t: &str) {
        self.observer.message(Level::Warning, t);
    }
    fn error(&self, t: &str) {
        self.observer.message(Level::Error, t);
    }

    // ----- settings -------------------------------------------------------

    fn apply_settings(&mut self, new: Settings, first: bool) {
        let old = std::mem::replace(&mut self.settings, new.clone());
        // Render
        let render_changed = first
            || old.render.mode != new.render.mode
            || old.render.fps != new.render.fps
            || old.render.texsize != new.render.texsize
            || old.render.compare != new.render.compare;
        if render_changed {
            match Self::make_lane(&self.gpu, new.render.texsize, self.size, &new) {
                Ok(lane) => self.main = lane,
                Err(e) => {
                    self.error(&format!("feedback size {}: {e}", new.render.texsize));
                    self.settings.render.texsize = self.main.engine.texsize();
                }
            }
            self.compare = if new.render.compare && self.main.engine.texsize() != 512 {
                Self::make_lane(&self.gpu, 512, self.size, &new)
                    .map_err(|e| self.error(&e))
                    .ok()
            } else {
                None
            };
            self.smooth = (new.render.mode == "smooth").then(SmoothState::new);
            self.upload_patch_images();
            // The new engines start without the camera: hand it over again.
            let available = self.video_available;
            let last = self.last_video.clone();
            for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
                lane.planner.set_video_available(available);
                if let Some(p) = &last {
                    lane.engine.set_video_frame(p);
                }
            }
        }
        for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
            lane.planner
                .set_output(self.size.0, self.size.1, parse_aspect(&new.render.aspect));
            lane.planner.set_soften(new.render.soften);
        }
        if !first && old.render.math != new.render.math {
            self.recompile_slots();
        }
        // Audio
        if first || old.audio.enabled != new.audio.enabled || old.audio.device != new.audio.device {
            self.audio = None;
            if new.audio.enabled {
                match AudioInput::open(new.audio.device.as_deref(), 1.0) {
                    Ok(a) => {
                        self.info(&format!("audio input: {}", a.0.name()));
                        self.audio = Some(a);
                    }
                    Err(e) => self.warn(&format!(
                        "audio input unavailable ({e}); running on a 24 Hz timer"
                    )),
                }
            }
        }
        // MIDI
        if first || old.midi.enabled != new.midi.enabled || old.midi.ports != new.midi.ports {
            self.open_midi();
        }
        // OSC
        if first || old.osc != new.osc {
            self.osc = None;
            if new.osc.enabled {
                match OscListener::open(new.osc.port) {
                    Ok(l) => self.osc = Some(l),
                    Err(e) => self.warn(&format!("OSC port {}: {e}", new.osc.port)),
                }
            }
        }
        // Art-Net
        if first || old.artnet != new.artnet {
            let wanted = new.artnet.input_enabled || new.artnet.output_enabled;
            match (&mut self.artnet, wanted) {
                (Some(a), true) => a.set_settings(new.artnet.clone()),
                (None, true) => match ArtNet::open(new.artnet.clone()) {
                    Ok(a) => self.artnet = Some(a),
                    Err(e) => self.warn(&format!("Art-Net port 6454: {e}")),
                },
                (_, false) => self.artnet = None,
            }
        }
        // Video
        if first || old.video != new.video {
            self.camera = None;
            self.video_file = None;
            self.video_label = "off".into();
            self.last_video = None;
            let mut available = false;
            match new.video.mode.as_str() {
                "camera" => match Camera::start(new.video.camera_index) {
                    Ok(c) => {
                        self.camera = Some(c);
                        self.camera_seq = 0;
                        self.video_label = format!("camera {}", new.video.camera_index);
                        available = true;
                    }
                    Err(e) => self.warn(&format!("camera: {e}")),
                },
                "file" => match new.video.file.as_ref().map(|p| VideoSource::open(p)) {
                    Some(Ok(mut v)) => {
                        if let Some(Ok(p)) = v.next(true) {
                            self.set_video_frame(&p);
                        }
                        self.video_file = Some(v);
                        self.video_label = new
                            .video
                            .file
                            .as_ref()
                            .map(|p| display_name(p))
                            .unwrap_or_default();
                        available = true;
                    }
                    Some(Err(e)) => self.warn(&format!("video: {e}")),
                    None => self.warn("video: no file chosen"),
                },
                _ => {}
            }
            self.video_available = available;
            for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
                lane.planner.set_video_available(available);
            }
        }
        if !first && old.performance.auto_switch != new.performance.auto_switch {
            self.last_switch = Instant::now();
        }
    }

    fn open_midi(&mut self) {
        self.midi = None; // closes the old connections first
        if !self.settings.midi.enabled {
            return;
        }
        let (inputs, errors) =
            MidiInputs::open(self.settings.midi.ports.as_deref(), self.midi_tx.clone());
        for e in errors {
            self.warn(&e);
        }
        if inputs.is_empty() {
            self.warn("MIDI: no input port connected (see the Control tab)");
        } else {
            self.info(&format!("MIDI connected: {}", inputs.names().join(", ")));
        }
        self.midi = Some(inputs);
    }

    fn set_video_frame(&mut self, p: &Picture) {
        self.last_video = Some(p.clone());
        self.main.engine.set_video_frame(p);
        if let Some(c) = &mut self.compare {
            c.engine.set_video_frame(p);
        }
    }

    // ----- patches -------------------------------------------------------

    fn compile(
        &self,
        name: String,
        path: Option<PathBuf>,
        source: String,
        base_dir: PathBuf,
    ) -> Result<Slot, String> {
        let patch = fnp::parse(&source).map_err(|e| format!("{name}: {e}"))?;
        let (images, img_err) = load_patch_images(&patch, &base_dir);
        for e in img_err {
            self.warn(&format!("{name}: image not loaded: {e}"));
        }
        let (mut controls, ctl_err) = PatchControls::from_patch(&patch);
        for e in ctl_err {
            self.warn(&format!("{name}: {e}"));
        }
        let map = midi_map(&patch);
        let params = PresetParams::new(&patch);
        let mut program = Program::new(patch, parse_math(&self.settings.render.math));
        controls.reset(&self.midi_state, &mut program);
        Ok(Slot {
            map,
            params,
            last_values: None,
            name,
            path,
            source,
            base_dir,
            program,
            controls,
            images,
        })
    }

    fn read_preset(&self, path: &std::path::Path) -> Result<Slot, String> {
        let bytes = std::fs::read(path).map_err(|e| format!("{}: {e}", path.display()))?;
        let base = path.parent().map(|p| p.to_path_buf()).unwrap_or_default();
        self.compile(
            display_name(path),
            Some(path.to_path_buf()),
            String::from_utf8_lossy(&bytes).into_owned(),
            base,
        )
    }

    fn set_slots(&mut self, slots: Vec<Slot>) {
        self.slots = slots;
        self.upload_patch_images();
        self.last_switch = Instant::now();
        if self.settings.performance.osd_titles {
            let title = self
                .slots
                .iter()
                .map(|s| s.name.as_str())
                .collect::<Vec<_>>()
                .join(" + ");
            self.show_osd(&title);
        }
    }

    fn upload_patch_images(&mut self) {
        let Some(slot) = self.slots.first() else {
            return;
        };
        let images = slot.images.clone();
        for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
            lane.engine.set_images(&images);
            lane.planner.set_image_sizes(
                images
                    .iter()
                    .map(|p| p.as_ref().map(|p| (p.width, p.height)))
                    .collect(),
            );
        }
    }

    fn recompile_slots(&mut self) {
        let old = std::mem::take(&mut self.slots);
        let mut new = Vec::new();
        for s in old {
            match self.compile(
                s.name.clone(),
                s.path.clone(),
                s.source.clone(),
                s.base_dir.clone(),
            ) {
                Ok(n) => new.push(n),
                Err(e) => self.error(&e),
            }
        }
        self.slots = new;
        self.upload_patch_images();
    }

    fn load_path(&mut self, path: &std::path::Path, from_playlist: bool) {
        match self.read_preset(path) {
            Ok(slot) => {
                if !from_playlist {
                    self.playlist_index = find_in(&self.playlist, path);
                }
                self.set_slots(vec![slot]);
            }
            Err(e) => self.error(&e),
        }
    }

    fn select(&mut self, index: usize) {
        if let Some(path) = self.playlist.get(index).cloned() {
            self.playlist_index = Some(index);
            self.load_path(&path, true);
        }
    }

    fn step_playlist(&mut self, delta: isize) {
        if self.playlist.is_empty() {
            return;
        }
        let n = self.playlist.len() as isize;
        let cur = self.playlist_index.map_or(-1, |i| i as isize);
        let next = (cur + delta).rem_euclid(n) as usize;
        self.select(next);
    }

    fn random_next(&mut self) {
        if self.playlist.len() < 2 {
            return self.step_playlist(1);
        }
        // xorshift: deterministic enough, no dependency
        self.rng ^= self.rng << 13;
        self.rng ^= self.rng >> 7;
        self.rng ^= self.rng << 17;
        let mut i = (self.rng % self.playlist.len() as u64) as usize;
        if Some(i) == self.playlist_index {
            i = (i + 1) % self.playlist.len();
        }
        self.select(i);
    }

    fn show_osd(&mut self, text: &str) {
        for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
            let pic = osd_picture(text, lane.planner.osd_scale());
            lane.planner.show_osd((pic.width, pic.height));
            lane.engine.set_osd(&pic);
        }
    }

    fn resize(&mut self, w: u32, h: u32) {
        let (w, h) = (w.max(1), h.max(1));
        self.size = (w, h);
        self.gpu.presenter.resize(&self.gpu.device, w, h);
        let aspect = parse_aspect(&self.settings.render.aspect);
        for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
            if let Err(e) = lane.engine.set_output_size(w, h) {
                self.observer
                    .message(Level::Error, &format!("output {w}×{h}: {e}"));
            }
            lane.planner.set_output(w, h, aspect);
        }
    }

    // ----- loop -----------------------------------------------------------

    fn handle(&mut self, c: Command) -> bool {
        match c {
            Command::Load(p) => self.load_path(&p, false),
            Command::LoadSource {
                name,
                source,
                base_dir,
            } => match self.compile(name, None, source, base_dir) {
                Ok(slot) => self.set_slots(vec![slot]),
                Err(e) => self.error(&e),
            },
            Command::SetPlaylist(list) => {
                // Keep our place: by index if we came from the list, else by the playing file.
                let cur = self
                    .playlist_index
                    .and_then(|i| self.playlist.get(i).cloned())
                    .or_else(|| {
                        (self.slots.len() == 1)
                            .then(|| self.slots[0].path.clone())
                            .flatten()
                    });
                self.playlist = list;
                self.playlist_index = cur.and_then(|c| find_in(&self.playlist, &c));
            }
            Command::Next => self.step_playlist(1),
            Command::Previous => self.step_playlist(-1),
            Command::Select(i) => self.select(i),
            Command::Mashup(paths) => {
                let mut slots = Vec::new();
                for p in paths {
                    match self.read_preset(&p) {
                        Ok(s) => slots.push(s),
                        Err(e) => self.error(&e),
                    }
                }
                if !slots.is_empty() {
                    self.playlist_index = None;
                    self.set_slots(slots);
                }
            }
            Command::Osd(t) => self.show_osd(&t),
            Command::Settings(s) => {
                let mut s = *s;
                s.fill_missing_controls();
                self.apply_settings(s, false)
            }
            Command::Resize(w, h) => self.resize(w, h),
            Command::Blackout(b) => self.blackout = b,
            Command::RescanMidi => self.open_midi(),
            Command::SetParam(i, k) => {
                self.set_param(i, k);
            }
            Command::ResetParams => self.reset_params(),
            Command::Shutdown => return false,
        }
        true
    }

    /// Get this frame's audio: live if available, else silence on a timer.
    fn next_audio(&mut self, deadline: Instant) -> AudioFrame {
        if let Some((_, rx)) = &self.audio {
            // Take everything that has arrived, so a backlog can't hide in
            // the channel (the assembler then skips to the newest frame).
            loop {
                match rx.try_recv() {
                    Ok(chunk) => self.assembler.push(&chunk),
                    Err(TryRecvError::Empty) => break,
                    Err(TryRecvError::Disconnected) => break,
                }
            }
            loop {
                if let Some(f) = self.assembler.next_frame() {
                    return f;
                }
                // Allow up to 3 frame periods for audio before falling back.
                let wait = (deadline + Duration::from_millis(84))
                    .saturating_duration_since(Instant::now());
                match rx.recv_timeout(wait) {
                    Ok(chunk) => self.assembler.push(&chunk),
                    Err(RecvTimeoutError::Timeout) => break,
                    Err(RecvTimeoutError::Disconnected) => {
                        self.audio = None;
                        self.warn("audio input stopped; running on a 24 Hz timer");
                        break;
                    }
                }
            }
        }
        let now = Instant::now();
        if deadline > now {
            std::thread::sleep(deadline - now);
        }
        AudioFrame::silent()
    }

    fn poll_inputs(&mut self) -> [f32; 8] {
        while let Ok((port, ev)) = self.midi_rx.try_recv() {
            self.midi_event(port, ev);
        }
        let mut events = Vec::new();
        if let Some(o) = &mut self.osc {
            o.poll(&mut events);
        }
        for e in events {
            self.osc_event(e);
        }
        self.artnet
            .as_mut()
            .map(|a| a.poll_input())
            .unwrap_or([0.0; 8])
    }

    /// Apply one OSC message and record it for the monitor.
    fn osc_event(&mut self, e: OscEvent) {
        let fmt = |v: Option<f32>| v.map_or("(none)".to_string(), |v| format!("{v}"));
        let (addr, args, routed, used): (String, String, String, bool) = match e {
            OscEvent::Variable(i, v) => {
                self.osc_vars[i] = v;
                let readers = self
                    .slots
                    .iter()
                    .filter(|s| s.source.contains(&format!("osc{}", i + 1)))
                    .count();
                let routed = if readers > 0 {
                    format!("osc{}", i + 1)
                } else {
                    format!("osc{} (the playing preset doesn't read it)", i + 1)
                };
                (
                    "/variable".into(),
                    format!("{} {v}", i + 1),
                    routed,
                    readers > 0,
                )
            }
            OscEvent::Patch(n) => {
                let ok = n >= 0 && (n as usize) < self.playlist.len();
                let routed = if ok {
                    let name = display_name(&self.playlist[n as usize]);
                    self.select(n as usize);
                    format!("selects preset {}: {name}", n + 1)
                } else {
                    format!("no preset {n} (library has {})", self.playlist.len())
                };
                ("/patch".into(), n.to_string(), routed, ok)
            }
            OscEvent::Osd(t) => {
                self.show_osd(&t);
                ("/osd".into(), t, "on-screen text".into(), true)
            }
            OscEvent::Midi(m) => {
                if let Some(ev) = crate::midi::decode(&m) {
                    self.midi_event(OSC_PORT_INDEX, ev);
                }
                return; // the MIDI path records it
            }
            OscEvent::Control(id, v) => {
                let addr = format!("/mm/{id}");
                let button = CONTROLS
                    .iter()
                    .any(|c| c.id == id && c.help.starts_with("button"));
                let values: Vec<u8> = match v {
                    Some(v) => vec![osc_to_7bit(v)],
                    None if button => vec![127, 0], // press + release
                    None => vec![],
                };
                if values.is_empty() {
                    let r = if CONTROLS.iter().any(|c| c.id == id) {
                        "needs a value 0.0–1.0".to_string()
                    } else {
                        "unknown control (see the control list)".to_string()
                    };
                    (addr, fmt(v), r, false)
                } else {
                    let mut label = None;
                    for val in values {
                        if let Some((l, effects)) = self.global.set(&id, val) {
                            label = Some(l);
                            self.apply_effects(effects);
                        }
                    }
                    match label {
                        Some(l) => (addr, fmt(v), format!("control: {l}"), true),
                        None => (
                            addr,
                            fmt(v),
                            "unknown control (see the control list)".into(),
                            false,
                        ),
                    }
                }
            }
            OscEvent::PresetControl(name, v) => {
                let addr = format!("/preset/{name}");
                let mut targets = Vec::new();
                for s in &mut self.slots {
                    let Some(row) = s.map.iter().find(|r| r.control == name).cloned() else {
                        continue;
                    };
                    let ch = if row.channel == 0 { 1 } else { row.channel };
                    let values: Vec<u8> = match v {
                        // Encoders take steps: +n → n, −n → 128−n (MIDI relative).
                        Some(v) if row.control_type == "differential" => {
                            let n = (v.round() as i32).clamp(-63, 63);
                            vec![if n >= 0 { n as u8 } else { (128 + n) as u8 }]
                        }
                        Some(v) => vec![osc_to_7bit(v)],
                        None => vec![127, 0],
                    };
                    for val in values {
                        self.midi_state.record(ch, row.cc, val);
                        for var in s.controls.control_change(ch, row.cc, val, &mut s.program) {
                            let vn = s.program.patch().symbols[var].name.clone();
                            if !targets.contains(&format!("{name} → {vn}")) {
                                targets.push(format!("{name} → {vn}"));
                            }
                        }
                    }
                }
                let used = !targets.is_empty();
                let r = if used {
                    targets.join(", ")
                } else {
                    format!("the playing preset has no control named \"{name}\"")
                };
                (addr, fmt(v), r, used)
            }
            OscEvent::Param(name, v) => {
                let addr = format!("/param/{name}");
                if name == "reset" {
                    self.reset_params();
                    (
                        addr,
                        fmt(v),
                        "all parameters back to the preset's own values".into(),
                        true,
                    )
                } else {
                    match (crate::params::find(&name), v) {
                        (Some(i), Some(k)) => {
                            let r = self.set_param(i, k);
                            (addr, fmt(v), r, true)
                        }
                        (Some(_), None) => (addr, fmt(v), "needs a value 0.0–1.0".into(), false),
                        (None, _) => (
                            addr,
                            fmt(v),
                            "no such parameter (see the parameter list)".into(),
                            false,
                        ),
                    }
                }
            }
            OscEvent::Unknown(addr, tags) => (
                addr,
                tags,
                "not an address Milkymist RS understands".into(),
                false,
            ),
        };
        if self.midi_batch.len() < 256 {
            self.midi_batch.push(MidiMonitorEntry {
                port: "OSC".into(),
                kind: addr,
                channel: 0,
                number: None,
                value: None,
                args: Some(args),
                routed,
                used,
            });
        }
    }

    /// Move preset parameter `i` (all playing presets). Returns a
    /// description for the monitor.
    fn set_param(&mut self, i: usize, knob: f32) -> String {
        let d = &PARAMS[i];
        let mut out = String::new();
        for s in &mut self.slots {
            let v = s.params.set_knob(i, knob, &mut s.program);
            let how = match s.params.info[i].mode {
                crate::params::Mode::Start => "starting value",
                crate::params::Mode::Override => "overrides the preset's equation",
            };
            out = format!("param {} {} = {v:.4} ({how})", i + 1, d.pfv.name());
        }
        out
    }

    fn reset_params(&mut self) {
        for s in &mut self.slots {
            s.params.reset(&mut s.program);
        }
    }

    /// Execute what a control asked for. Settings changes are applied,
    /// then reported so the app saves them and the UI updates.
    fn apply_effects(&mut self, effects: Vec<Effect>) {
        let mut s = self.settings.clone();
        for e in effects {
            match e {
                Effect::Previous => self.step_playlist(-1),
                Effect::Next => self.step_playlist(1),
                Effect::Blackout => self.blackout = !self.blackout,
                Effect::ShowTitle => {
                    let t = self
                        .slots
                        .iter()
                        .map(|s| s.name.as_str())
                        .collect::<Vec<_>>()
                        .join(" + ");
                    self.show_osd(&t);
                }
                Effect::ToggleAuto => s.performance.auto_switch = !s.performance.auto_switch,
                Effect::ToggleRandom => s.performance.random = !s.performance.random,
                Effect::ToggleTitles => s.performance.osd_titles = !s.performance.osd_titles,
                Effect::ToggleSoften => s.render.soften = !s.render.soften,
                Effect::ToggleCompare => s.render.compare = !s.render.compare,
                Effect::CycleAspect => {
                    s.render.aspect = match s.render.aspect.as_str() {
                        "stretch" => "fit",
                        "fit" => "fill",
                        _ => "stretch",
                    }
                    .into()
                }
                Effect::Interval(sec) => s.performance.interval_seconds = sec,
                Effect::FeedbackSize(n) => s.render.texsize = n,
                Effect::Gain(g) => s.audio.gain = (g * 100.0).round() / 100.0,
                Effect::ResetParams => self.reset_params(),
            }
        }
        if s != self.settings {
            self.apply_settings(s, false);
            self.observer.settings_changed(&self.settings);
        }
    }

    /// Apply one MIDI message and record it for the monitor.
    fn midi_event(&mut self, port: usize, ev: MidiEvent) {
        let port = if port == OSC_PORT_INDEX {
            "OSC /midi".to_string()
        } else {
            self.midi
                .as_ref()
                .and_then(|m| m.names().get(port).cloned())
                .unwrap_or_else(|| format!("port {port}"))
        };
        let entry = |kind: &str,
                     channel: u8,
                     number: Option<u16>,
                     value: Option<u16>,
                     routed: String,
                     used: bool| {
            MidiMonitorEntry {
                port: port.clone(),
                kind: kind.into(),
                channel,
                number,
                value,
                args: None,
                routed,
                used,
            }
        };
        let e = match ev {
            MidiEvent::ControlChange {
                channel,
                controller,
                value,
            } if channel == self.settings.midi.param_channel => {
                // The parameter channel: CC n = parameter n, on every preset.
                let i = controller as usize;
                let (routed, used) = if (1..=PARAMS.len()).contains(&i) {
                    (
                        self.set_param(i - 1, value as f32 / 127.0),
                        !self.slots.is_empty(),
                    )
                } else {
                    (
                        format!("no parameter {i} (parameters are CC 1–{})", PARAMS.len()),
                        false,
                    )
                };
                entry(
                    "CC",
                    channel,
                    Some(controller as u16),
                    Some(value as u16),
                    routed,
                    used,
                )
            }
            MidiEvent::ControlChange {
                channel,
                controller,
                value,
            } => {
                self.midi_state.record(channel, controller, value);
                let mut targets = Vec::new();
                let several = self.slots.len() > 1;
                for s in &mut self.slots {
                    for var in s
                        .controls
                        .control_change(channel, controller, value, &mut s.program)
                    {
                        let control = s
                            .map
                            .iter()
                            .find(|r| r.variable_id == Some(var) && r.cc == controller)
                            .map(|r| r.control.clone())
                            .unwrap_or_default();
                        let name = &s.program.patch().symbols[var].name;
                        targets.push(if several {
                            format!("{control} → {name} ({})", s.name)
                        } else {
                            format!("{control} → {name}")
                        });
                    }
                }
                let (labels, triggers) = self.global.control_change(
                    &self.settings.midi.global,
                    channel,
                    controller,
                    value,
                );
                targets.extend(labels.iter().map(|l| format!("global: {l}")));
                self.apply_effects(triggers);
                let used = !targets.is_empty();
                let routed = if used {
                    targets.join(", ")
                } else {
                    "not used by the playing preset or a global control".into()
                };
                entry(
                    "CC",
                    channel,
                    Some(controller as u16),
                    Some(value as u16),
                    routed,
                    used,
                )
            }
            MidiEvent::ProgramChange { channel, program } => {
                let p = program as usize;
                if !self.settings.midi.program_change_selects {
                    entry(
                        "Program",
                        channel,
                        Some(program as u16),
                        None,
                        "ignored (turned off in the Control tab)".into(),
                        false,
                    )
                } else if let Some(path) = self.playlist.get(p).cloned() {
                    self.select(p);
                    entry(
                        "Program",
                        channel,
                        Some(program as u16),
                        None,
                        format!("selects preset {}: {}", p + 1, display_name(&path)),
                        true,
                    )
                } else {
                    entry(
                        "Program",
                        channel,
                        Some(program as u16),
                        None,
                        format!("no preset {} (library has {})", p + 1, self.playlist.len()),
                        false,
                    )
                }
            }
            MidiEvent::NoteOn {
                channel,
                note,
                velocity,
            } => entry(
                "Note on",
                channel,
                Some(note as u16),
                Some(velocity as u16),
                "not used".into(),
                false,
            ),
            MidiEvent::NoteOff { channel, note } => entry(
                "Note off",
                channel,
                Some(note as u16),
                None,
                "not used".into(),
                false,
            ),
            MidiEvent::PitchBend { channel, value } => entry(
                "Pitch bend",
                channel,
                None,
                Some(value),
                "not used".into(),
                false,
            ),
            MidiEvent::Other { status } => entry(
                &format!("Other 0x{status:02X}"),
                0,
                None,
                None,
                "not used".into(),
                false,
            ),
        };
        // Keep the batch bounded if a controller floods us.
        if self.midi_batch.len() < 256 {
            self.midi_batch.push(e);
        }
    }

    /// Smooth mode: collect audio, pace the frame, advance the 24 Hz clock.
    /// Returns the latest 1/24 s of audio and how many preset ticks are due;
    /// `phase` is left at the display's position between two ticks.
    fn smooth_clock(&mut self, cap: Option<Duration>) -> (AudioFrame, u32) {
        let mut gone = false;
        let sm = self.smooth.as_mut().expect("smooth mode");
        if let Some((_, rx)) = &self.audio {
            loop {
                match rx.try_recv() {
                    Ok(chunk) => sm.window.push(&chunk),
                    Err(TryRecvError::Empty) => break,
                    Err(TryRecvError::Disconnected) => {
                        gone = true;
                        break;
                    }
                }
            }
        }
        if let Some(cap) = cap {
            let due = sm.last_frame + cap;
            let now = Instant::now();
            if due > now {
                std::thread::sleep(due - now);
            }
        }
        let now = Instant::now();
        let dt = now.duration_since(sm.last_frame).as_secs_f32().min(0.25);
        sm.last_frame = now;
        sm.phase += dt * FPS as f32;
        let mut ticks = sm.phase.floor() as u32;
        sm.phase -= ticks as f32;
        if sm.pending.is_none() {
            // Start: one tick to draw and one waiting.
            ticks = ticks.max(2);
        }
        // After a stall, catch up at most 3 ticks rather than racing.
        let ticks = ticks.min(3);
        let audio = sm.window.frame();
        if gone {
            self.audio = None;
            self.warn("audio input stopped; running without sound");
        }
        (audio, ticks)
    }

    /// One original frame of preset logic: the per-frame equations, knobs,
    /// global controls and the per-vertex mesh (into each lane's `mesh`).
    fn tick_presets(
        &mut self,
        tick: u32,
        levels: &mm_audio::Levels,
        idmx: [f32; 8],
    ) -> FrameValues {
        let k = tick as usize % self.slots.len();
        if self.slots.len() > 1 && !self.slots[k].images.is_empty() {
            let images = self.slots[k].images.clone();
            for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
                lane.engine.set_images(&images);
                lane.planner.set_image_sizes(
                    images
                        .iter()
                        .map(|p| p.as_ref().map(|p| (p.width, p.height)))
                        .collect(),
                );
            }
        }
        let inputs = FrameInputs {
            // Exact, not accumulated: no rounding error builds up over hours.
            time: (tick as f64 / FPS as f64) as f32,
            frame: tick as f32,
            bass: levels.bass,
            mid: levels.mid,
            treb: levels.treb,
            bass_att: levels.bass_att,
            mid_att: levels.mid_att,
            treb_att: levels.treb_att,
            idmx,
            osc: self.osc_vars,
        };
        let slot = &mut self.slots[k];
        let global = &self.global;
        let mut values = slot.program.eval_frame(&inputs);
        // Preset parameters moved by knobs (overrides), then global controls.
        slot.params.apply(&mut values);
        slot.last_values = Some(values.clone());
        // Global controls act on the preset's output, so they work on every preset.
        global.apply_values(&mut values);
        for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
            let n = lane.engine.texsize();
            slot.program.eval_mesh(&values, n, &mut lane.mesh);
            global.apply_mesh(&mut lane.mesh, n);
        }
        if tick % 6 == 0 {
            let mut rows: Vec<(String, f32)> = Pfv::ALL
                .iter()
                .map(|p| (p.name().to_string(), values.get(*p)))
                .collect();
            for (i, sym) in slot.program.patch().symbols.iter().enumerate() {
                if sym.builtin.is_none()
                    && sym.constant.is_none()
                    && !matches!(sym.name.as_str(), "x" | "y" | "rad")
                {
                    rows.push((sym.name.clone(), slot.program.variable(i)));
                }
            }
            self.observer.inspector(&rows);
        }
        values
    }

    fn run(&mut self, rx: &Receiver<Command>) {
        let period = Duration::from_secs_f64(1.0 / FPS as f64);
        let mut deadline = Instant::now() + period;
        'outer: loop {
            loop {
                match rx.try_recv() {
                    Ok(c) => {
                        if !self.handle(c) {
                            break 'outer;
                        }
                    }
                    Err(TryRecvError::Empty) => break,
                    Err(TryRecvError::Disconnected) => break 'outer,
                }
            }
            // Exact: one frame per 2,000 audio samples (24 fps). Smooth: one
            // frame per display refresh; the presets tick at 24 Hz inside.
            let (audio, ticks) = match self.smooth.as_mut() {
                None => (self.next_audio(deadline), 1u32),
                Some(_) => self.smooth_clock(period_cap(&self.settings)),
            };
            let work_start = Instant::now();
            deadline = (deadline + period).max(Instant::now());
            let idmx = self.poll_inputs();
            if !self.midi_batch.is_empty() {
                self.observer.midi(&self.midi_batch);
                self.midi_batch.clear();
            }

            // Video input for this frame.
            if let Some(cam) = &self.camera {
                if let Some((seq, pic)) = cam.latest(self.camera_seq) {
                    self.camera_seq = seq;
                    self.set_video_frame(&pic);
                }
            } else if let Some(v) = &mut self.video_file {
                match v.next(false) {
                    Some(Ok(p)) => self.set_video_frame(&p),
                    Some(Err(e)) => self.warn(&e),
                    None => {}
                }
            }

            let audio = apply_gain(audio, self.settings.audio.gain);
            let mut levels = match &self.smooth {
                Some(sm) => sm.levels,
                None => mm_audio::Levels::default(),
            };
            let mut dmx_out = [0.0f32; 8];
            if !self.slots.is_empty() {
                // Preset logic: once per original frame.
                for _ in 0..ticks {
                    levels = self.analyzer.analyze(&audio);
                    let tick = self.smooth.as_ref().map_or(self.frame, |s| s.tick);
                    // Smooth: draw the tick that was waiting, then prepare the next.
                    if self.smooth.as_ref().is_some_and(|s| s.pending.is_some()) {
                        for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
                            lane.engine.render(&lane.plan);
                            std::mem::swap(&mut lane.plan, &mut lane.shown);
                        }
                    }
                    let values = self.tick_presets(tick, &levels, idmx);
                    for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
                        lane.planner
                            .plan(&values, &lane.mesh, &audio, &mut lane.plan);
                        if self.smooth.is_none() {
                            lane.engine.render(&lane.plan);
                        }
                    }
                    if let Some(sm) = &mut self.smooth {
                        sm.levels = levels;
                        sm.tick = sm.tick.wrapping_add(1);
                        sm.pending = Some(values.get(Pfv::Decay));
                    }
                    dmx_out = DMX.map(|p| values.get(p));
                }
                // Smooth: show the drawn tick moved `phase` of the way to the next.
                if let Some(sm) = &self.smooth {
                    if let Some(decay) = sm.pending {
                        let t = sm.phase;
                        let (brightness, floor) = deep_decay(decay as f64, t as f64);
                        for lane in std::iter::once(&mut self.main).chain(self.compare.as_mut()) {
                            scale_mesh(&lane.plan.mesh, &lane.neutral, t, &mut lane.between);
                            lane.engine.render_between(
                                &lane.shown,
                                &lane.between,
                                brightness,
                                floor,
                            );
                        }
                    }
                }
            }
            if let Some(a) = &mut self.artnet {
                a.send_output(dmx_out);
            }

            // Present.
            if self.blackout {
                self.main.engine.clear_screen();
                if let Some(c) = &mut self.compare {
                    c.engine.clear_screen();
                }
            }
            let split = self.compare.as_ref().map(|c| (&c.engine, self.size.0 / 2));
            // Left half = 512 reference when comparing: present(a=512, b=HD).
            let result = match split {
                Some((reference, half)) => self
                    .gpu
                    .presenter
                    .present(reference, Some((&self.main.engine, half))),
                None => self.gpu.presenter.present(&self.main.engine, None),
            };
            if let Err(e) = result {
                self.warn(&format!("{e}; recreating surface"));
                self.recreate_surface();
            }

            let gpu_errors: Vec<String> = self
                .gpu
                .errors
                .lock()
                .map(|mut v| std::mem::take(&mut *v))
                .unwrap_or_default();
            if let Some(first) = gpu_errors.first() {
                if !self.fall_back_to_exact(&format!("GPU error: {first}")) {
                    self.error(&format!("GPU error: {first}"));
                }
            }

            // Bookkeeping.
            self.work_window.0 += work_start.elapsed();
            self.work_window.1 += 1;
            self.frame = self.frame.wrapping_add(1);
            // Exact, not accumulated: no rounding error builds up over hours.
            self.time = (self.frame as f64 / FPS as f64) as f32;
            let (since, count) = &mut self.fps_window;
            *count += 1;
            if since.elapsed() >= Duration::from_secs(1) {
                self.fps = *count as f32 / since.elapsed().as_secs_f32();
                *since = Instant::now();
                *count = 0;
                let (sum, n) = self.work_window;
                self.work_ms = if n > 0 {
                    sum.as_secs_f32() * 1000.0 / n as f32
                } else {
                    0.0
                };
                self.work_window = (Duration::ZERO, 0);
            }
            if self.frame % 6 == 0 {
                self.report(levels);
            }
            let p = &self.settings.performance;
            if p.auto_switch
                && self.last_switch.elapsed().as_secs_f32() >= p.interval_seconds.max(1.0)
            {
                if p.random {
                    self.random_next();
                } else {
                    self.step_playlist(1);
                }
                self.last_switch = Instant::now();
            }
        }
    }

    fn recreate_surface(&mut self) {
        let surface = match (self.gpu.factory)(&self.gpu.instance) {
            Ok(s) => s,
            Err(e) => return self.error(&format!("surface: {e}")),
        };
        match Presenter::new(
            &self.gpu.device,
            &self.gpu.adapter,
            surface,
            self.size.0,
            self.size.1,
        ) {
            Ok(p) => self.gpu.presenter = p,
            Err(e) => self.error(&e.to_string()),
        }
    }

    fn report(&self, l: mm_audio::Levels) {
        let gpu = self.gpu.adapter.get_info();
        let status = Status {
            gpu: format!("{} ({:?})", gpu.name, gpu.backend),
            fps: self.fps,
            work_ms: self.work_ms,
            budget_ms: match (&self.smooth, self.settings.render.fps) {
                (None, _) => 1000.0 / FPS as f32,
                (Some(_), 0) => 1000.0 / self.fps.max(1.0),
                (Some(_), f) => 1000.0 / f as f32,
            },
            mode: if self.smooth.is_some() {
                "smooth"
            } else {
                "exact"
            }
            .into(),
            audio_skipped: self.assembler.skipped,
            frame: self.frame,
            presets: self.slots.iter().map(|s| s.name.clone()).collect(),
            playlist_index: self.playlist_index,
            playlist_len: self.playlist.len(),
            texsize: self.main.engine.texsize(),
            output: self.size,
            bass: l.bass,
            mid: l.mid,
            treb: l.treb,
            bass_att: l.bass_att,
            mid_att: l.mid_att,
            treb_att: l.treb_att,
            audio: self
                .audio
                .as_ref()
                .map_or("timer (no input)".into(), |a| a.0.name().to_string()),
            midi_ports: self
                .midi
                .as_ref()
                .map(|m| m.names().to_vec())
                .unwrap_or_default(),
            osc: self
                .osc
                .as_ref()
                .map_or("off".into(), |_| format!("UDP {}", self.settings.osc.port)),
            artnet: match &self.artnet {
                None => "off".into(),
                Some(a) => format!(
                    "{}{}",
                    if a.settings().input_enabled {
                        format!("in u{} ", a.settings().input_universe)
                    } else {
                        String::new()
                    },
                    if a.settings().output_enabled {
                        format!("out u{}", a.settings().output_universe)
                    } else {
                        String::new()
                    }
                ),
            },
            video: self.video_label.clone(),
            blackout: self.blackout,
            global: self.global.rows(&self.settings.midi.global),
            param_channel: self.settings.midi.param_channel,
            params: self.slots.first().map(param_rows).unwrap_or_default(),
            midi_map: self
                .slots
                .iter()
                .flat_map(|s| {
                    s.map.iter().map(|row| MidiMapLive {
                        preset: s.name.clone(),
                        value: row.variable_id.map(|v| s.program.variable(v)),
                        row: row.clone(),
                    })
                })
                .collect(),
            controls: self.slots.iter().map(|s| s.controls.len()).sum(),
        };
        self.observer.status(&status);
    }
}
