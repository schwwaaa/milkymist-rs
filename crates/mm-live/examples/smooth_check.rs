//! Does smooth mode look like the original?
//!
//!     cargo run --release -p mm-live --example smooth_check -- [seconds] [texsize] [preset names…]
//!
//! For each preset it runs the same seconds of the same test sound twice —
//! the original (RGB565) and smooth mode's feedback (10-bit colour, with
//! the hardware's rounding fade reproduced) — and compares the final
//! pictures: mean difference per colour channel (0–255) and the mean
//! brightness of each. It writes, in `smooth-check/`:
//!
//! * `<preset>.png` — original on the left, smooth on the right;
//! * `<preset>-between.png` — five smooth-mode displayed frames from one
//!   original frame to the next (t = 0, 0.2, 0.4, 0.6, 0.8), the frames a
//!   60 fps display shows in between.
//!
//! What to expect: feedback presets are chaotic — tiny differences grow —
//! so the two pictures are never pixel-identical. They should match in
//! brightness, density, motion and colour; smooth has no RGB565 banding.

use fnp::{FrameInputs, MathMode, Mesh, Program};
use mm_audio::{Analyzer, Clip, FPS};
use mm_engine::pixel::Depth;
use mm_engine::plan::deep_decay;
use mm_engine::{FramePlan, GpuEngine, Planner};
use mm_live::library::scan;
use mm_live::smooth::{neutral_mesh, scale_mesh};
use std::path::Path;

const W: u32 = 640;
const H: u32 = 480;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let seconds: f32 = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(4.0);
    let texsize: u32 = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(512);
    let names: Vec<String> = args.iter().skip(3).cloned().collect();
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
    let clip = Clip::test_signal(seconds + 1.0);
    let out = Path::new("smooth-check");
    std::fs::create_dir_all(out).unwrap();
    println!("preset,mean_diff,brightness_original,brightness_smooth");
    for e in scan(&root) {
        if !names.is_empty() && !names.iter().any(|n| e.name.contains(n.as_str())) {
            continue;
        }
        let src = String::from_utf8_lossy(&std::fs::read(&e.path).unwrap()).into_owned();
        let Ok(patch) = fnp::parse(&src) else {
            continue;
        };
        let dir = e.path.parent().unwrap();
        let (a, _) = run(&patch, dir, &clip, seconds, texsize, Depth::Rgb565);
        let (b, between) = run(&patch, dir, &clip, seconds, texsize, Depth::Deep30);
        let (mut diff, mut la, mut lb) = (0u64, 0u64, 0u64);
        for (p, q) in a.iter().zip(&b) {
            for c in 0..3 {
                diff += (p[c] as i32 - q[c] as i32).unsigned_abs() as u64;
                la += p[c] as u64;
                lb += q[c] as u64;
            }
        }
        let n = (a.len() * 3) as f64;
        println!(
            "\"{}\",{:.1},{:.1},{:.1}",
            e.name,
            diff as f64 / n,
            la as f64 / n,
            lb as f64 / n
        );
        let safe: String = e
            .name
            .chars()
            .map(|c| {
                if c.is_alphanumeric() || c == '-' {
                    c
                } else {
                    '_'
                }
            })
            .collect();
        save(&out.join(format!("{safe}.png")), &[a, b]);
        save(&out.join(format!("{safe}-between.png")), &between);
    }
}

/// Pictures side by side (each W×H).
fn save(path: &Path, pics: &[Vec<[u8; 3]>]) {
    let (w, h) = (W as usize, H as usize);
    let n = pics.len();
    let mut img = vec![0u8; w * n * h * 3];
    for (k, pic) in pics.iter().enumerate() {
        for y in 0..h {
            for x in 0..w {
                img[(y * n * w + k * w + x) * 3..][..3].copy_from_slice(&pic[y * w + x]);
            }
        }
    }
    let f = std::fs::File::create(path).unwrap();
    let mut enc = png::Encoder::new(std::io::BufWriter::new(f), W * n as u32, H);
    enc.set_color(png::ColorType::Rgb);
    enc.set_depth(png::BitDepth::Eight);
    enc.write_header().unwrap().write_image_data(&img).unwrap();
}

/// Run one preset; returns the final screen and, for Deep30, five
/// in-between screens toward the next frame.
fn run(
    patch: &fnp::Patch,
    dir: &Path,
    clip: &Clip,
    seconds: f32,
    texsize: u32,
    depth: Depth,
) -> (Vec<[u8; 3]>, Vec<Vec<[u8; 3]>>) {
    let mut engine = GpuEngine::headless_depth(texsize, W, H, depth).expect("GPU");
    let mut planner = Planner::new(texsize);
    planner.set_output(W, H, mm_engine::Aspect::Stretch);
    planner.set_depth(depth);
    let (images, _) = mm_engine::images::load_patch_images(patch, dir);
    engine.set_images(&images);
    planner.set_image_sizes(
        images
            .iter()
            .map(|p| p.as_ref().map(|p| (p.width, p.height)))
            .collect(),
    );
    let mut prog = Program::new(patch.clone(), MathMode::Pfpu);
    let mut analyzer = Analyzer::new();
    let (mut plan, mut shown) = (FramePlan::default(), FramePlan::default());
    let mut mesh = Mesh::default();
    let mut decay = 1.0;
    let ticks = (seconds * FPS as f32) as usize;
    for n in 0..=ticks {
        let audio = clip.frame(n);
        let l = analyzer.analyze(&audio);
        let v = prog.eval_frame(&FrameInputs {
            time: n as f32 / FPS as f32,
            frame: n as f32,
            bass: l.bass,
            mid: l.mid,
            treb: l.treb,
            bass_att: l.bass_att,
            mid_att: l.mid_att,
            treb_att: l.treb_att,
            idmx: [0.0; 8],
            osc: [0.0; 4],
        });
        prog.eval_mesh(&v, texsize, &mut mesh);
        std::mem::swap(&mut plan, &mut shown);
        planner.plan(&v, &mesh, &audio, &mut plan);
        decay = v.get(fnp::Pfv::Decay);
        if n < ticks {
            engine.render(&plan);
        }
    }
    // Last drawn frame = `shown`; `plan` = the next one, not drawn.
    let rgb = |e: &GpuEngine| -> Vec<[u8; 3]> {
        e.read_screen().iter().map(|&c| depth.to_rgb8(c)).collect()
    };
    let last = rgb(&engine);
    let mut between = Vec::new();
    if depth == Depth::Deep30 {
        let neutral = neutral_mesh(texsize).points;
        let mut m = Vec::new();
        for i in 0..5 {
            let t = i as f32 / 5.0;
            scale_mesh(&plan.mesh, &neutral, t, &mut m);
            let (b, floor) = deep_decay(decay as f64, t as f64);
            engine.render_between(&shown, &m, b, floor);
            between.push(rgb(&engine));
        }
    }
    (last, between)
}
