//! Per-preset frame cost, split by stage, for every preset.
//!
//!     cargo run --release -p mm-live --example bench -- [texsize] [frames]
//!
//! Prints one CSV line per preset: CPU time for the per-frame equations,
//! the per-vertex mesh (33×33), planning (incl. waveform/border drawing
//! lists), the number of overlay shapes (lines, rectangles), and the GPU
//! time per frame (render + wait).
//!
//! The last columns are for smooth mode at 60 fps: the preset's own frames
//! still happen 24 times a second (everything above), and every displayed
//! frame adds an in-between view (`between_us`: one warp + the screen). So
//! one 60 fps frame costs on average 0.4 × (frame + vertex + plan + gpu) +
//! between, and `pct_of_60fps` is that against the 16.7 ms a 60 fps frame
//! may take. Under 100 = holds 60; under 50 = room for 120 Hz displays.
//!
//! By default the GPU uses smooth mode's 10-bit colour; set BENCH_EXACT=1
//! for the original RGB565. Run it on the target machine: GPU numbers from
//! a software renderer only rank presets, they don't predict a real GPU.

use fnp::{FrameInputs, MathMode, Mesh, Program};
use mm_audio::{Analyzer, Clip, FPS};
use mm_engine::pixel::Depth;
use mm_engine::{FramePlan, GpuEngine, Planner};
use mm_live::library::scan;
use std::path::Path;
use std::time::Instant;

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let texsize: u32 = args.get(1).and_then(|s| s.parse().ok()).unwrap_or(512);
    let frames: usize = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(120);
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
    let only: Option<String> = std::env::var("BENCH_ONLY").ok();
    let clip = Clip::test_signal(frames as f32 / FPS as f32 + 1.0);
    let depth = if std::env::var_os("BENCH_EXACT").is_some() {
        Depth::Rgb565
    } else {
        Depth::Deep30
    };
    let mut engine = GpuEngine::headless_depth(texsize, 1024, 768, depth).expect("GPU");
    eprintln!("GPU: {:?}", engine.adapter_info().map(|i| i.name.clone()));
    println!("preset,frame_us,vertex_us,plan_us,shapes,gpu_us,total_us,between_us,frame60_us,pct_of_60fps");
    for e in scan(&root) {
        if only
            .as_ref()
            .is_some_and(|o| !o.split(',').any(|n| e.name.contains(n)))
        {
            continue;
        }
        let src = String::from_utf8_lossy(&std::fs::read(&e.path).unwrap()).into_owned();
        let patch = fnp::parse(&src).unwrap();
        let mut prog = Program::new(patch, MathMode::Pfpu);
        let mut planner = Planner::new(texsize);
        planner.set_output(1024, 768, mm_engine::Aspect::Stretch);
        planner.set_depth(depth);
        let neutral = mm_live::smooth::neutral_mesh(texsize).points;
        let mut between = Vec::new();
        let (images, _) =
            mm_engine::images::load_patch_images(prog.patch(), e.path.parent().unwrap());
        engine.set_images(&images);
        planner.set_image_sizes(
            images
                .iter()
                .map(|p| p.as_ref().map(|p| (p.width, p.height)))
                .collect(),
        );
        let mut analyzer = Analyzer::new();
        let mut mesh = Mesh::default();
        let mut plan = FramePlan::default();
        let (mut t_frame, mut t_vertex, mut t_plan, mut t_gpu, mut touches) =
            (0u128, 0u128, 0u128, 0u128, 0usize);
        let mut t_between = 0u128;
        for n in 0..frames {
            let audio = clip.frame(n);
            let l = analyzer.analyze(&audio);
            let inputs = FrameInputs {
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
            };
            let t0 = Instant::now();
            let v = prog.eval_frame(&inputs);
            let t1 = Instant::now();
            prog.eval_mesh(&v, texsize, &mut mesh);
            let t2 = Instant::now();
            planner.plan(&v, &mesh, &audio, &mut plan);
            if std::env::var_os("BENCH_NO_OVERLAY").is_some() {
                plan.overlay.clear();
            }
            let t3 = Instant::now();
            if std::env::var_os("BENCH_CPU_ONLY").is_none() {
                engine.render(&plan);
                engine.wait();
            }
            let t4 = Instant::now();
            if depth == Depth::Deep30 && std::env::var_os("BENCH_CPU_ONLY").is_none() {
                // One in-between view halfway to the next frame.
                mm_live::smooth::scale_mesh(&plan.mesh, &neutral, 0.5, &mut between);
                let (b, floor) = mm_engine::plan::deep_decay(v.get(fnp::Pfv::Decay) as f64, 0.5);
                engine.render_between(&plan, &between, b, floor);
                engine.wait();
            }
            let t5 = Instant::now();
            if n >= 10 {
                // skip warm-up (shader compilation, allocations)
                t_frame += (t1 - t0).as_micros();
                t_vertex += (t2 - t1).as_micros();
                t_plan += (t3 - t2).as_micros();
                t_gpu += (t4 - t3).as_micros();
                t_between += (t5 - t4).as_micros();
                touches += plan.overlay.len();
            }
        }
        let k = (frames - 10) as u128;
        let total = (t_frame + t_vertex + t_plan + t_gpu) / k;
        let frame60 = (t_frame + t_vertex + t_plan + t_gpu) * 2 / 5 / k + t_between / k;
        println!(
            "\"{}\",{},{},{},{},{},{},{},{},{}",
            e.name,
            t_frame / k,
            t_vertex / k,
            t_plan / k,
            touches / (frames - 10),
            t_gpu / k,
            total,
            t_between / k,
            frame60,
            frame60 * 100 / 16_667
        );
    }
}
