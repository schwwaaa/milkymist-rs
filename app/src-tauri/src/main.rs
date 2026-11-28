//! Milkymist RS desktop app.
//!
//! Two windows:
//!
//! * **output** — a native window (no webview) that wgpu draws into
//!   directly. Put it on the projector and make it fullscreen.
//! * **controls** — the HTML control surface in `app/src`.
//!
//! All rendering lives in `mm-live`'s render thread. This file only wires
//! windows, settings files and UI commands to it.

#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use mm_live::library::{scan, PresetEntry};
use mm_live::{
    Command, Level, Observer, OutputTarget, RuntimeHandle, Settings, Status, SurfaceFactory,
};
use serde::{Deserialize, Serialize};
use std::path::{Path, PathBuf};
use std::sync::Mutex;
use tauri::{Emitter, Manager};

const OUTPUT: &str = "output";
const CONTROLS: &str = "controls";

/// What the app remembers between launches (`config.json`).
#[derive(Clone, Debug, Default, Serialize, Deserialize)]
#[serde(default, rename_all = "camelCase")]
struct AppConfig {
    settings: Settings,
    /// Extra preset folders added by the user.
    folders: Vec<PathBuf>,
    last_preset: Option<PathBuf>,
}

struct Paths {
    /// Presets shipped with the app (read-only inside the .app bundle).
    bundled: PathBuf,
    /// Where new and edited presets are saved.
    user: PathBuf,
    config_file: PathBuf,
}

struct AppState {
    runtime: RuntimeHandle,
    config: Mutex<AppConfig>,
    library: Mutex<Vec<PresetEntry>>,
    paths: Paths,
}

impl AppState {
    fn save_config(&self) -> Result<(), String> {
        let cfg = self.config.lock().map_err(|e| e.to_string())?.clone();
        let json = serde_json::to_string_pretty(&cfg).map_err(|e| e.to_string())?;
        if let Some(dir) = self.paths.config_file.parent() {
            std::fs::create_dir_all(dir).map_err(|e| e.to_string())?;
        }
        std::fs::write(&self.paths.config_file, json).map_err(|e| e.to_string())
    }

    /// Rescan every preset folder and hand the order to the runtime as the playlist.
    fn rescan(&self) -> Vec<PresetEntry> {
        let folders = self
            .config
            .lock()
            .map(|c| c.folders.clone())
            .unwrap_or_default();
        let mut all = scan(&self.paths.bundled);
        for e in scan(&self.paths.user) {
            all.push(PresetEntry {
                folder: join_folder("My presets", &e.folder),
                ..e
            });
        }
        for f in folders {
            let label = f
                .file_name()
                .map(|n| n.to_string_lossy().into_owned())
                .unwrap_or_default();
            for e in scan(&f) {
                all.push(PresetEntry {
                    folder: join_folder(&label, &e.folder),
                    ..e
                });
            }
        }
        self.runtime.send(Command::SetPlaylist(
            all.iter().map(|e| e.path.clone()).collect(),
        ));
        if let Ok(mut l) = self.library.lock() {
            *l = all.clone();
        }
        all
    }

    fn is_bundled(&self, p: &Path) -> bool {
        p.starts_with(&self.paths.bundled)
    }
}

fn join_folder(a: &str, b: &str) -> String {
    if b.is_empty() {
        a.to_string()
    } else {
        format!("{a}/{b}")
    }
}

// ----- runtime → UI ---------------------------------------------------------

struct Emit {
    app: tauri::AppHandle,
    /// `MILKYMIST_LOG_STATUS=1`: also print status to the terminal (diagnostics).
    log: bool,
}

#[derive(Clone, Serialize)]
struct Message<'a> {
    level: Level,
    text: &'a str,
}

impl Observer for Emit {
    fn status(&self, status: &Status) {
        if self.log && status.frame % 24 < 6 {
            eprintln!(
                "[status] {} · frame {} · {:.1} fps · work {:.1}/{:.1} ms · {} · {}² → {}×{} · audio: {} · bass {:.2}",
                status.mode,
                status.frame,
                status.fps,
                status.work_ms,
                status.budget_ms,
                status.presets.join(" + "),
                status.texsize,
                status.output.0,
                status.output.1,
                status.audio,
                status.bass
            );
        }
        let _ = self.app.emit_to(CONTROLS, "mm-status", status);
    }
    fn inspector(&self, rows: &[(String, f32)]) {
        let _ = self.app.emit_to(CONTROLS, "mm-inspector", rows);
    }
    fn midi(&self, events: &[mm_live::runtime::MidiMonitorEntry]) {
        let _ = self.app.emit_to(CONTROLS, "mm-midi", events);
    }
    fn settings_changed(&self, settings: &Settings) {
        // A MIDI/OSC control changed a setting: keep the in-memory config in
        // step and tell the UI, which saves it through `apply_settings`.
        if let Some(state) = self.app.try_state::<AppState>() {
            if let Ok(mut c) = state.config.lock() {
                c.settings = settings.clone();
            }
        }
        let _ = self.app.emit_to(CONTROLS, "mm-settings", settings);
    }
    fn message(&self, level: Level, text: &str) {
        eprintln!("[{level:?}] {text}");
        let _ = self
            .app
            .emit_to(CONTROLS, "mm-message", Message { level, text });
    }
}

// ----- commands ---------------------------------------------------------------

type State<'a> = tauri::State<'a, AppState>;

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct Devices {
    audio: Vec<String>,
    midi: Vec<String>,
    cameras: Vec<mm_live::camera::CameraInfo>,
    camera_permission: String,
    monitors: Vec<String>,
}

#[derive(Serialize)]
#[serde(rename_all = "camelCase")]
struct InitialState {
    config: AppConfig,
    library: Vec<PresetEntry>,
    bundled_dir: PathBuf,
    user_dir: PathBuf,
    devices: Devices,
}

fn devices(app: &tauri::AppHandle) -> Devices {
    Devices {
        audio: mm_live::audio_in::list_devices(),
        midi: mm_live::midi::list_ports().unwrap_or_default(),
        cameras: mm_live::camera::list(),
        camera_permission: mm_live::camera::permission().to_string(),
        monitors: app
            .available_monitors()
            .unwrap_or_default()
            .iter()
            .enumerate()
            .map(|(i, m)| {
                let s = m.size();
                format!(
                    "{} — {}×{}",
                    m.name()
                        .cloned()
                        .unwrap_or_else(|| format!("Display {}", i + 1)),
                    s.width,
                    s.height
                )
            })
            .collect(),
    }
}

#[tauri::command]
fn get_state(app: tauri::AppHandle, state: State) -> Result<InitialState, String> {
    Ok(InitialState {
        config: state.config.lock().map_err(|e| e.to_string())?.clone(),
        library: state.library.lock().map_err(|e| e.to_string())?.clone(),
        bundled_dir: state.paths.bundled.clone(),
        user_dir: state.paths.user.clone(),
        devices: devices(&app),
    })
}

#[tauri::command]
fn list_devices(app: tauri::AppHandle) -> Devices {
    devices(&app)
}

#[tauri::command]
fn rescan_library(state: State) -> Vec<PresetEntry> {
    state.rescan()
}

/// Show a native dialog. Dialogs must run on the main (UI) thread, so the
/// command (which is `async`, i.e. on a worker thread) hands the work to it
/// and waits for the answer.
fn on_main<T: Send + 'static>(
    app: &tauri::AppHandle,
    f: impl FnOnce() -> T + Send + 'static,
) -> Result<T, String> {
    let (tx, rx) = std::sync::mpsc::channel();
    app.run_on_main_thread(move || {
        let _ = tx.send(f());
    })
    .map_err(|e| e.to_string())?;
    rx.recv().map_err(|e| e.to_string())
}

/// Opens a folder picker and adds the folder to the library.
#[tauri::command]
async fn add_library_folder(
    app: tauri::AppHandle,
    state: State<'_>,
) -> Result<Vec<PresetEntry>, String> {
    let picked = on_main(&app, || {
        rfd::FileDialog::new()
            .set_title("Add preset folder")
            .pick_folder()
    })?;
    let Some(path) = picked else {
        return Ok(state.library.lock().map_err(|e| e.to_string())?.clone());
    };
    {
        let mut c = state.config.lock().map_err(|e| e.to_string())?;
        if !c.folders.contains(&path) {
            c.folders.push(path);
        }
    }
    state.save_config()?;
    Ok(state.rescan())
}

#[tauri::command]
fn remove_library_folder(state: State, path: PathBuf) -> Result<Vec<PresetEntry>, String> {
    state
        .config
        .lock()
        .map_err(|e| e.to_string())?
        .folders
        .retain(|f| *f != path);
    state.save_config()?;
    Ok(state.rescan())
}

#[tauri::command]
fn load_preset(state: State, path: PathBuf) -> Result<(), String> {
    state.runtime.send(Command::Load(path.clone()));
    state.config.lock().map_err(|e| e.to_string())?.last_preset = Some(path);
    state.save_config()
}

#[tauri::command]
fn next_preset(state: State) {
    state.runtime.send(Command::Next);
}

#[tauri::command]
fn previous_preset(state: State) {
    state.runtime.send(Command::Previous);
}

#[tauri::command]
fn mashup(state: State, paths: Vec<PathBuf>) -> Result<(), String> {
    if paths.len() < 2 {
        return Err("select at least two presets for a mashup".into());
    }
    state.runtime.send(Command::Mashup(paths));
    Ok(())
}

#[tauri::command]
fn show_osd(state: State, text: String) {
    state.runtime.send(Command::Osd(text));
}

#[tauri::command]
fn set_blackout(state: State, on: bool) {
    state.runtime.send(Command::Blackout(on));
}

#[tauri::command]
fn apply_settings(state: State, settings: Settings) -> Result<(), String> {
    state.config.lock().map_err(|e| e.to_string())?.settings = settings.clone();
    state.runtime.send(Command::Settings(Box::new(settings)));
    state.save_config()
}

#[tauri::command]
fn read_preset(path: PathBuf) -> Result<String, String> {
    std::fs::read(&path)
        .map(|b| String::from_utf8_lossy(&b).into_owned())
        .map_err(|e| format!("{}: {e}", path.display()))
}

/// Compile editor text and play it. Returns the parse error, if any, so the
/// editor can show it next to the code.
#[tauri::command]
fn apply_source(
    state: State,
    name: String,
    source: String,
    path: Option<PathBuf>,
) -> Result<(), String> {
    fnp::parse(&source).map_err(|e| e.to_string())?;
    let base_dir = path
        .as_ref()
        .and_then(|p| p.parent().map(Path::to_path_buf))
        .unwrap_or_else(|| state.paths.bundled.clone());
    state.runtime.send(Command::LoadSource {
        name,
        source,
        base_dir,
    });
    Ok(())
}

/// Save editor text. Bundled presets are read-only, so edits to them (and
/// new presets) go to the user folder under `name`. Returns the saved path.
#[tauri::command]
fn save_preset(
    state: State,
    name: String,
    source: String,
    path: Option<PathBuf>,
) -> Result<PathBuf, String> {
    let target = match path {
        Some(p) if !state.is_bundled(&p) => p,
        _ => {
            let clean: String = name
                .chars()
                .map(|c| {
                    if c.is_alphanumeric() || " -_.()".contains(c) {
                        c
                    } else {
                        '_'
                    }
                })
                .collect();
            let clean = clean.trim().trim_end_matches(".fnp").to_string();
            if clean.is_empty() {
                return Err("enter a preset name".into());
            }
            std::fs::create_dir_all(&state.paths.user).map_err(|e| e.to_string())?;
            state.paths.user.join(format!("{clean}.fnp"))
        }
    };
    std::fs::write(&target, source).map_err(|e| format!("{}: {e}", target.display()))?;
    state.rescan();
    Ok(target)
}

#[tauri::command]
async fn pick_video(app: tauri::AppHandle, folder: bool) -> Result<Option<PathBuf>, String> {
    on_main(&app, move || {
        let d = rfd::FileDialog::new();
        if folder {
            d.set_title("Choose a folder of video frames").pick_folder()
        } else {
            d.set_title("Choose a still image")
                .add_filter("Images", &["png", "jpg", "jpeg"])
                .pick_file()
        }
    })
}

/// The built-in CC assignments of the global controls.
#[tauri::command]
fn default_global_bindings() -> Vec<mm_live::settings::GlobalBinding> {
    mm_live::global::default_bindings()
}

/// Move a preset parameter from the UI (index into the parameter table,
/// knob position 0–1).
#[tauri::command]
fn set_param(state: State, index: usize, knob: f32) {
    state.runtime.send(Command::SetParam(index, knob));
}

/// All preset parameters back to the preset's own values.
#[tauri::command]
fn reset_params(state: State) {
    state.runtime.send(Command::ResetParams);
}

/// Reopen MIDI ports (after plugging in a device or enabling IAC).
#[tauri::command]
fn rescan_midi(state: State) {
    state.runtime.send(Command::RescanMidi);
}

#[tauri::command]
fn request_camera_permission() {
    mm_live::camera::request_permission();
}

fn output_window(app: &tauri::AppHandle) -> Result<tauri::Window, String> {
    app.get_window(OUTPUT)
        .ok_or_else(|| "output window is not available".to_string())
}

#[tauri::command]
fn toggle_fullscreen(app: tauri::AppHandle) -> Result<bool, String> {
    let w = output_window(&app)?;
    w.show().map_err(|e| e.to_string())?;
    let next = !w.is_fullscreen().map_err(|e| e.to_string())?;
    w.set_fullscreen(next).map_err(|e| e.to_string())?;
    Ok(next)
}

/// Move the output window to display `index` and make it fullscreen there.
#[tauri::command]
fn output_to_monitor(app: tauri::AppHandle, index: usize) -> Result<(), String> {
    let w = output_window(&app)?;
    let monitors = app.available_monitors().map_err(|e| e.to_string())?;
    let m = monitors.get(index).ok_or("no such display")?;
    w.show().map_err(|e| e.to_string())?;
    w.set_fullscreen(false).map_err(|e| e.to_string())?;
    w.set_position(*m.position()).map_err(|e| e.to_string())?;
    w.set_fullscreen(true).map_err(|e| e.to_string())
}

#[tauri::command]
fn show_output(app: tauri::AppHandle) -> Result<(), String> {
    let w = output_window(&app)?;
    w.show().map_err(|e| e.to_string())?;
    w.set_focus().map_err(|e| e.to_string())
}

// ----- startup ----------------------------------------------------------------

fn find_bundled(app: &tauri::App) -> PathBuf {
    let mut candidates = Vec::new();
    if let Ok(r) = app.path().resource_dir() {
        candidates.push(r.join("presets"));
    }
    // `cargo tauri dev` / `cargo run`: the repository's preset folder.
    candidates.push(Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets"));
    candidates
        .into_iter()
        .find(|p| p.join("Geiss - Tornado.fnp").exists())
        .map(|p| p.canonicalize().unwrap_or(p))
        .unwrap_or_default()
}

fn setup(app: &mut tauri::App) -> Result<(), Box<dyn std::error::Error>> {
    let handle = app.handle().clone();
    let config_dir = app.path().app_config_dir()?;
    let paths = Paths {
        bundled: find_bundled(app),
        user: app
            .path()
            .document_dir()
            .unwrap_or_else(|_| config_dir.clone())
            .join("Milkymist RS Presets"),
        config_file: config_dir.join("config.json"),
    };
    let config: AppConfig = std::fs::read(&paths.config_file)
        .ok()
        .and_then(|b| {
            serde_json::from_slice(&b)
                .map_err(|e| eprintln!("config.json ignored: {e}"))
                .ok()
        })
        .unwrap_or_default();
    let mut config = config;
    config.settings.fill_missing_controls();

    // The projector window: native, 4:3 like the original VGA output.
    let output = tauri::window::WindowBuilder::new(app, OUTPUT)
        .title("Milkymist RS · Output")
        .inner_size(1024.0, 768.0)
        .min_inner_size(320.0, 240.0)
        .resizable(true)
        .build()?;
    let size = output.inner_size()?;

    // The first surface is created here, on the main thread (required on macOS).
    let instance = mm_live::new_instance();
    let surface = instance.create_surface(output.clone())?;
    let factory_window = output.clone();
    let factory: SurfaceFactory = Box::new(move |inst: &wgpu::Instance| {
        let (tx, rx) = std::sync::mpsc::channel();
        let (inst, win) = (inst.clone(), factory_window.clone());
        factory_window
            .run_on_main_thread(move || {
                let _ = tx.send(inst.create_surface(win).map_err(|e| e.to_string()));
            })
            .map_err(|e| e.to_string())?;
        rx.recv().map_err(|e| e.to_string())?
    });

    let mut library = scan(&paths.bundled);
    library.extend(scan(&paths.user));
    let first = config
        .last_preset
        .clone()
        .filter(|p| p.exists())
        .or_else(|| {
            library
                .iter()
                .find(|e| e.name == "Geiss - Tornado")
                .map(|e| e.path.clone())
        })
        .or_else(|| library.first().map(|e| e.path.clone()));

    let runtime = mm_live::start(
        OutputTarget {
            instance,
            surface,
            factory,
            size: (size.width, size.height),
        },
        config.settings.clone(),
        Vec::new(),
        first,
        Box::new(Emit {
            app: handle.clone(),
            log: std::env::var_os("MILKYMIST_LOG_STATUS").is_some(),
        }),
    )?;

    let rt = runtime.clone();
    output.on_window_event({
        let output = output.clone();
        move |event| match event {
            tauri::WindowEvent::Resized(s) => rt.send(Command::Resize(s.width, s.height)),
            tauri::WindowEvent::ScaleFactorChanged { new_inner_size, .. } => {
                rt.send(Command::Resize(new_inner_size.width, new_inner_size.height))
            }
            // Closing the output only hides it; "Show output" brings it back.
            tauri::WindowEvent::CloseRequested { api, .. } => {
                api.prevent_close();
                let _ = output.set_fullscreen(false);
                let _ = output.hide();
            }
            _ => {}
        }
    });
    if let Some(controls) = app.get_webview_window(CONTROLS) {
        let rt = runtime.clone();
        let h = handle.clone();
        controls.on_window_event(move |event| {
            if matches!(event, tauri::WindowEvent::CloseRequested { .. }) {
                rt.send(Command::Shutdown);
                h.exit(0);
            }
        });
    }

    let state = AppState {
        runtime,
        config: Mutex::new(config),
        library: Mutex::new(Vec::new()),
        paths,
    };
    state.rescan();
    app.manage(state);
    Ok(())
}

fn main() {
    tauri::Builder::default()
        .setup(setup)
        .invoke_handler(tauri::generate_handler![
            get_state,
            list_devices,
            rescan_library,
            add_library_folder,
            remove_library_folder,
            load_preset,
            next_preset,
            previous_preset,
            mashup,
            show_osd,
            set_blackout,
            apply_settings,
            read_preset,
            apply_source,
            save_preset,
            pick_video,
            request_camera_permission,
            rescan_midi,
            set_param,
            reset_params,
            default_global_bindings,
            toggle_fullscreen,
            output_to_monitor,
            show_output,
        ])
        .run(tauri::generate_context!())
        .expect("error while running Milkymist RS");
}

#[cfg(test)]
mod tests {
    /// The editor's "New" template (in app.js) must compile.
    #[test]
    fn editor_template_parses() {
        let js = include_str!("../../src/app.js");
        let start = js.find("const TEMPLATE = `").unwrap() + "const TEMPLATE = `".len();
        let end = start + js[start..].find("`;").unwrap();
        let patch = fnp::parse(&js[start..end]).expect("template parses");
        assert!(!patch.per_frame.is_empty() && !patch.per_vertex.is_empty());
    }
}
