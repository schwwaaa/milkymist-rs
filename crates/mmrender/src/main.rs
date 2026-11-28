//! `mmrender` — render a Milkymist/Flickernoise preset to PNG frames.
//!
//! ```text
//! mmrender "presets/Geiss - Tornado.fnp" --audio song.wav --seconds 10 --out out/tornado
//! ```
//!
//! Without `--audio` a built-in test signal is used. One frame is 1/24 s of
//! audio, as on the Milkymist One.

use anyhow::{bail, Context, Result};
use clap::{Parser, ValueEnum};
use fnp::{FrameInputs, MathMode, Mesh, Program};
use mm_audio::{Analyzer, Clip, FPS};
use mm_engine::images::load_patch_images;
use mm_engine::pixel::to_rgb8;
use mm_engine::{Aspect, CpuEngine, FramePlan, GpuEngine, Picture, Planner, Rgb8};
use std::path::{Path, PathBuf};
use std::time::Instant;

#[derive(Clone, Copy, ValueEnum)]
enum EngineKind {
    /// wgpu compute shaders (Metal on macOS).
    Gpu,
    /// CPU reference implementation (slow, for checking).
    Cpu,
}

#[derive(Clone, Copy, ValueEnum)]
enum Math {
    /// Emulate the Milkymist PFPU (authentic).
    Pfpu,
    /// Plain IEEE floats.
    Ieee,
}

#[derive(Clone, Copy, ValueEnum)]
enum AspectArg {
    /// Fill the output (the original stretched to 4:3).
    Stretch,
    /// 4:3 picture with black bars.
    Fit,
    /// 4:3 proportions, filling the output, cropped.
    Fill,
}

#[derive(Parser)]
#[command(version, about = "Render a Flickernoise .fnp preset to PNG frames")]
struct Args {
    /// The .fnp preset to render.
    preset: PathBuf,
    /// WAV file driving the audio analysis. Defaults to a built-in test signal.
    #[arg(long)]
    audio: Option<PathBuf>,
    /// How many seconds to render (default: whole WAV, or 10 s of test signal).
    #[arg(long)]
    seconds: Option<f32>,
    /// Stand-in for the camera: a PNG/JPEG still, or a folder of PNG/JPEG
    /// frames played one per video frame (looping). Used by presets that set
    /// `video_a`.
    #[arg(long)]
    video: Option<PathBuf>,
    /// Feedback image size: 512 is the original; 1024-8192 for high resolution.
    #[arg(long, default_value_t = 512)]
    texsize: u32,
    /// Output width in pixels.
    #[arg(long, default_value_t = 640)]
    width: u32,
    /// Output height in pixels.
    #[arg(long, default_value_t = 480)]
    height: u32,
    /// Output folder (created if missing).
    #[arg(long, default_value = "out")]
    out: PathBuf,
    /// Save every Nth frame (all frames are still computed).
    #[arg(long, default_value_t = 1)]
    every: u32,
    /// Also save the square feedback image next to each screen frame.
    #[arg(long)]
    feedback: bool,
    /// How the square picture is placed on the output.
    #[arg(long, value_enum, default_value_t = AspectArg::Stretch)]
    aspect: AspectArg,
    /// Add the per-frame blur a 512² feedback would have (only above 512).
    #[arg(long)]
    soften: bool,
    #[arg(long, value_enum, default_value_t = EngineKind::Gpu)]
    engine: EngineKind,
    #[arg(long, value_enum, default_value_t = Math::Pfpu)]
    math: Math,
}

enum Engine {
    Gpu(Box<GpuEngine>),
    Cpu(Box<CpuEngine>),
}

impl Engine {
    fn render(&mut self, plan: &FramePlan) {
        match self {
            Engine::Gpu(e) => e.render(plan),
            Engine::Cpu(e) => e.render(plan),
        }
    }
    fn set_images(&mut self, images: &[Option<Picture>]) {
        match self {
            Engine::Gpu(e) => e.set_images(images),
            Engine::Cpu(e) => e.set_images(images.to_vec()),
        }
    }
    fn set_video_frame(&mut self, frame: &Picture) {
        match self {
            Engine::Gpu(e) => e.set_video_frame(frame),
            Engine::Cpu(e) => e.set_video_frame(frame.clone()),
        }
    }
    fn screen(&self) -> Vec<u32> {
        match self {
            Engine::Gpu(e) => e.read_screen(),
            Engine::Cpu(e) => e.screen().to_vec(),
        }
    }
    fn feedback(&self) -> Vec<u32> {
        match self {
            Engine::Gpu(e) => e.read_feedback(),
            Engine::Cpu(e) => e.feedback().to_vec(),
        }
    }
}

fn write_png(path: &Path, pixels: &[u32], w: u32, h: u32) -> Result<()> {
    let file =
        std::fs::File::create(path).with_context(|| format!("creating {}", path.display()))?;
    let mut enc = png::Encoder::new(std::io::BufWriter::new(file), w, h);
    enc.set_color(png::ColorType::Rgb);
    enc.set_depth(png::BitDepth::Eight);
    let mut writer = enc.write_header()?;
    let data: Vec<u8> = pixels.iter().flat_map(|&c| to_rgb8(c)).collect();
    writer.write_image_data(&data)?;
    Ok(())
}

/// The camera stand-in: one still, or a sorted list of frame files.
enum VideoSource {
    Still(Picture),
    Frames(Vec<PathBuf>),
}

impl VideoSource {
    fn open(path: &Path) -> Result<Self> {
        if path.is_dir() {
            let mut frames: Vec<PathBuf> = std::fs::read_dir(path)?
                .filter_map(|e| e.ok().map(|e| e.path()))
                .filter(|p| {
                    p.extension().and_then(|e| e.to_str()).is_some_and(|e| {
                        matches!(e.to_ascii_lowercase().as_str(), "png" | "jpg" | "jpeg")
                    })
                })
                .collect();
            frames.sort();
            if frames.is_empty() {
                bail!("{} contains no .png/.jpg frames", path.display());
            }
            Ok(VideoSource::Frames(frames))
        } else {
            let img = Rgb8::load(path).with_context(|| format!("loading {}", path.display()))?;
            Ok(VideoSource::Still(Picture::camera_field(&img)))
        }
    }

    fn frame(&self, n: usize) -> Result<Option<Picture>> {
        match self {
            VideoSource::Still(_) => Ok(None), // uploaded once
            VideoSource::Frames(list) => {
                let path = &list[n % list.len()];
                let img =
                    Rgb8::load(path).with_context(|| format!("loading {}", path.display()))?;
                Ok(Some(Picture::camera_field(&img)))
            }
        }
    }
}

fn main() -> Result<()> {
    let args = Args::parse();
    if args.every == 0 {
        bail!("--every must be at least 1");
    }
    let src = std::fs::read(&args.preset)
        .with_context(|| format!("reading {}", args.preset.display()))?;
    let src = String::from_utf8_lossy(&src);
    let patch = fnp::parse(&src).map_err(|e| anyhow::anyhow!("{}: {e}", args.preset.display()))?;
    let math = match args.math {
        Math::Pfpu => MathMode::Pfpu,
        Math::Ieee => MathMode::Ieee,
    };
    let base_dir = args.preset.parent().unwrap_or(Path::new(".")).to_path_buf();
    let (images, image_errors) = load_patch_images(&patch, &base_dir);
    for e in &image_errors {
        eprintln!("warning: image not loaded: {e}");
    }
    let mut program = Program::new(patch, math);

    let clip = match &args.audio {
        Some(p) => Clip::load_wav(p).with_context(|| format!("loading {}", p.display()))?,
        None => Clip::test_signal(args.seconds.unwrap_or(10.0)),
    };
    let frames = match args.seconds {
        Some(s) => (s * FPS as f32) as usize,
        None => clip.frame_count(),
    };

    let mut engine = match args.engine {
        EngineKind::Gpu => {
            let e = GpuEngine::headless(args.texsize, args.width, args.height)?;
            if let Some(info) = e.adapter_info() {
                println!("GPU: {} ({:?})", info.name, info.backend);
            }
            Engine::Gpu(Box::new(e))
        }
        EngineKind::Cpu => Engine::Cpu(Box::new(CpuEngine::new(
            args.texsize,
            args.width,
            args.height,
        ))),
    };
    std::fs::create_dir_all(&args.out)
        .with_context(|| format!("creating {}", args.out.display()))?;
    println!(
        "Rendering {frames} frames ({:.1} s) of {} at {}² feedback → {}×{}",
        frames as f32 / FPS as f32,
        args.preset.display(),
        args.texsize,
        args.width,
        args.height
    );

    let mut analyzer = Analyzer::new();
    let mut planner = Planner::new(args.texsize);
    planner.set_output(
        args.width,
        args.height,
        match args.aspect {
            AspectArg::Stretch => Aspect::Stretch,
            AspectArg::Fit => Aspect::Fit43,
            AspectArg::Fill => Aspect::Fill43,
        },
    );
    planner.set_soften(args.soften);
    planner.set_image_sizes(
        images
            .iter()
            .map(|p| p.as_ref().map(|p| (p.width, p.height)))
            .collect(),
    );
    engine.set_images(&images);
    let video = match &args.video {
        Some(p) => Some(VideoSource::open(p)?),
        None => None,
    };
    if let Some(VideoSource::Still(pic)) = &video {
        engine.set_video_frame(pic);
    }
    planner.set_video_available(video.is_some());
    let mut mesh = Mesh::default();
    let mut plan = FramePlan::default();
    let mut time = 0.0f32;
    let started = Instant::now();
    let mut saved = 0;
    for n in 0..frames {
        if let Some(v) = &video {
            if let Some(pic) = v.frame(n)? {
                engine.set_video_frame(&pic);
            }
        }
        let audio = clip.frame(n);
        let l = analyzer.analyze(&audio);
        let inputs = FrameInputs {
            time,
            frame: n as f32,
            bass: l.bass,
            mid: l.mid,
            treb: l.treb,
            bass_att: l.bass_att,
            mid_att: l.mid_att,
            treb_att: l.treb_att,
            ..Default::default()
        };
        time = (time as f64 + 1.0 / FPS as f64) as f32;
        let values = program.eval_frame(&inputs);
        program.eval_mesh(&values, args.texsize, &mut mesh);
        planner.plan(&values, &mesh, &audio, &mut plan);
        engine.render(&plan);
        if n as u32 % args.every == 0 {
            let path = args.out.join(format!("frame_{n:05}.png"));
            write_png(&path, &engine.screen(), args.width, args.height)?;
            if args.feedback {
                let path = args.out.join(format!("feedback_{n:05}.png"));
                write_png(&path, &engine.feedback(), args.texsize, args.texsize)?;
            }
            saved += 1;
        }
    }
    let secs = started.elapsed().as_secs_f64();
    println!(
        "Done: {saved} PNGs in {} ({:.1} frames/s including PNG writing)",
        args.out.display(),
        frames as f64 / secs
    );
    Ok(())
}
