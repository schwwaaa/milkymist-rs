//! The GPU engine must produce exactly the same pixels as the CPU reference
//! (`tmu.rs`, `pixel.rs`), frame after frame, on real presets.
//!
//! Needs a GPU adapter. On machines without one (some CI runners), install
//! a software Vulkan driver (Linux: `mesa-vulkan-drivers`). If no adapter is
//! found the test prints a notice and passes, so set `MM_REQUIRE_GPU=1` in
//! CI to turn that into a failure.

use fnp::{parse, FrameInputs, MathMode, Mesh, Program};
use mm_audio::{Analyzer, AudioFrame, FRAME_SAMPLES, SAMPLE_RATE};
use mm_engine::images::load_patch_images;
use mm_engine::osd::osd_picture;
use mm_engine::pixel::Depth;
use mm_engine::{Aspect, CpuEngine, EngineError, FramePlan, GpuEngine, Picture, Planner, Rgb8};

/// Deterministic test audio: a pulsing bass line, a mid tone and noise.
fn audio(frame: usize) -> AudioFrame {
    let mut seed = 0x1234_5678u32.wrapping_add(frame as u32 * 7919);
    let samples = (0..FRAME_SAMPLES)
        .flat_map(|i| {
            let t = (frame * FRAME_SAMPLES + i) as f32 / SAMPLE_RATE as f32;
            let pulse = if (t * 2.0).fract() < 0.25 { 1.0 } else { 0.3 };
            seed = seed.wrapping_mul(1_664_525).wrapping_add(1_013_904_223);
            let noise = ((seed >> 16) as f32 / 65536.0 - 0.5) * 3000.0;
            let v = 14000.0 * pulse * (std::f32::consts::TAU * 55.0 * t).sin()
                + 5000.0 * (std::f32::consts::TAU * 880.0 * t).sin()
                + noise;
            let l = v.clamp(-32768.0, 32767.0) as i16;
            let r = (v * 0.8 + 2000.0 * (std::f32::consts::TAU * 330.0 * t).sin())
                .clamp(-32768.0, 32767.0) as i16;
            [l, r]
        })
        .collect();
    AudioFrame { samples }
}

fn gpu(texsize: u32, w: u32, h: u32, depth: Depth) -> Option<GpuEngine> {
    match GpuEngine::headless_depth(texsize, w, h, depth) {
        Ok(e) => Some(e),
        Err(EngineError::NoAdapter(msg)) => {
            if std::env::var_os("MM_REQUIRE_GPU").is_some() {
                panic!("no GPU adapter: {msg}");
            }
            eprintln!("skipping GPU test: no adapter ({msg})");
            None
        }
        Err(e) => panic!("{e}"),
    }
}

fn compare(preset: &str, texsize: u32, frames: usize) {
    compare_with(preset, texsize, frames, None);
}

fn compare_with(preset: &str, texsize: u32, frames: usize, camera: Option<&str>) {
    compare_full(preset, texsize, frames, camera, Options::default());
}

/// Extra engine features to exercise.
#[derive(Default, Clone, Copy)]
struct Options {
    soften: bool,
    aspect: Aspect,
    size: Option<(u32, u32)>,
    osd: bool,
    /// 10/10/10 format with a frame scale (24/fps) as in the smooth mode.
    deep: Option<f32>,
}

fn compare_full(preset: &str, texsize: u32, frames: usize, camera: Option<&str>, opt: Options) {
    let (w, h) = opt.size.unwrap_or((640, 480));
    let depth = if opt.deep.is_some() {
        Depth::Deep30
    } else {
        Depth::Rgb565
    };
    let Some(mut gpu) = gpu(texsize, w, h, depth) else {
        return;
    };
    let path = format!("{}/../../presets/{preset}", env!("CARGO_MANIFEST_DIR"));
    let src = String::from_utf8_lossy(&std::fs::read(&path).expect(&path)).into_owned();
    let patch = parse(&src).unwrap();
    let presets = std::path::Path::new(&path).parent().unwrap().to_path_buf();
    let (images, errors) = load_patch_images(&patch, &presets);
    assert!(errors.is_empty(), "{errors:?}");
    let mut program = Program::new(patch, MathMode::Pfpu);
    let mut cpu = CpuEngine::new(texsize, w, h);
    cpu.set_depth(depth);
    let mut planner = Planner::new(texsize);
    planner.set_depth(depth);
    if let Some(k) = opt.deep {
        planner.set_frame_scale(k);
    }
    planner.set_output(w, h, opt.aspect);
    planner.set_soften(opt.soften);
    if opt.osd {
        let pic = osd_picture(preset, planner.osd_scale());
        planner.show_osd((pic.width, pic.height));
        cpu.set_osd(pic.clone());
        gpu.set_osd(&pic);
    }
    planner.set_image_sizes(
        images
            .iter()
            .map(|p| p.as_ref().map(|p| (p.width, p.height)))
            .collect(),
    );
    cpu.set_images(images.clone());
    gpu.set_images(&images);
    if let Some(cam) = camera {
        let field = Picture::camera_field(&Rgb8::load(&presets.join(cam)).unwrap());
        cpu.set_video_frame(field.clone());
        gpu.set_video_frame(&field);
        planner.set_video_available(true);
    }
    let mut layers_seen = 0usize;
    let mut analyzer = Analyzer::new();
    let mut mesh = Mesh::default();
    let mut plan = FramePlan::default();
    let mut time = 0.0f32;
    for frame in 0..frames {
        let a = audio(frame);
        let l = analyzer.analyze(&a);
        let inputs = FrameInputs {
            time,
            frame: frame as f32,
            bass: l.bass,
            mid: l.mid,
            treb: l.treb,
            bass_att: l.bass_att,
            mid_att: l.mid_att,
            treb_att: l.treb_att,
            ..Default::default()
        };
        time += 1.0 / 24.0;
        let v = program.eval_frame(&inputs);
        program.eval_mesh(&v, texsize, &mut mesh);
        planner.plan(&v, &mesh, &a, &mut plan);
        layers_seen += plan.layer_count();
        cpu.render(&plan);
        gpu.render(&plan);
        let (gf, gs) = (gpu.read_feedback(), gpu.read_screen());
        let fb_diff = gf
            .iter()
            .zip(cpu.feedback())
            .filter(|(a, b)| a != b)
            .count();
        let sc_diff = gs.iter().zip(cpu.screen()).filter(|(a, b)| a != b).count();
        assert!(
            fb_diff == 0 && sc_diff == 0,
            "{preset} @ {texsize}: frame {frame}: {fb_diff} feedback / {sc_diff} screen pixels differ"
        );
    }
    let lit = cpu.feedback().iter().filter(|&&c| c != 0).count();
    eprintln!("{preset} @ {texsize}: {frames} frames identical, {lit} lit feedback pixels, {layers_seen} layer blits");
    if camera.is_some() {
        assert!(layers_seen > 0, "{preset}: camera layer never drawn");
    }
    assert!(
        lit > 0,
        "{preset}: nothing was drawn, the test proves little"
    );
}

#[test]
fn tornado_wave_mode_2_wrap() {
    compare("Geiss - Tornado.fnp", 512, 60);
}

#[test]
fn borders_and_motion_vectors() {
    for p in [
        "Philpraxis - Eight bit starfield.fnp",
        "Rovastar & Idiot24-7 - Balk Acid.fnp",
        "Lekernel - Musique de telephone.fnp",
        "Illusion & Rovastar - Clouded Bottle.fnp",
    ] {
        compare(p, 512, 40);
    }
}

#[test]
fn rovastar_and_echo_presets() {
    for p in [
        "Geiss - Shift.fnp",
        "Geiss - Eggs.fnp",
        "Aderrasi - Airs.fnp",
        "Krash - Digital Flame.fnp",
    ] {
        compare(p, 512, 40);
    }
}

#[test]
fn hd_feedback_1024() {
    compare("Geiss - Tornado.fnp", 1024, 20);
}

#[test]
fn image_layers() {
    for p in [
        "Lekernel - Star Ballet.fnp",
        "Lekernel - Sailing.fnp",
        "Lekernel - Starpainter.fnp",
    ] {
        compare(p, 512, 40);
    }
}

#[test]
fn image_layers_hd() {
    compare("Lekernel - Sailing.fnp", 1024, 15);
}

#[test]
fn camera_layer() {
    // Any picture can stand in for the camera; use one shipped with the presets.
    compare_with(
        "Lekernel & Krash - Personal Shroomery.fnp",
        512,
        30,
        Some("pleiades.jpg"),
    );
    compare_with("Lekernel - Disc Explosion.fnp", 512, 30, Some("m_logo.png"));
}

#[test]
fn hd_softening_matches() {
    let opt = Options {
        soften: true,
        ..Default::default()
    };
    compare_full("Geiss - Tornado.fnp", 1024, 12, None, opt);
}

#[test]
fn aspect_modes_and_osd_match() {
    let fit = Options {
        aspect: Aspect::Fit43,
        size: Some((800, 450)),
        osd: true,
        ..Default::default()
    };
    compare_full("Aderrasi - Airs.fnp", 512, 20, None, fit);
    let fill = Options {
        aspect: Aspect::Fill43,
        size: Some((800, 450)),
        osd: true,
        ..Default::default()
    };
    compare_full("Geiss - Eggs.fnp", 512, 20, None, fill);
}

/// The presets with the most overlay pixel writes per frame (thick
/// waveforms, many motion vectors), where many writes hit the same pixel:
/// checks that the parallel, per-pixel overlay pass applies them in exactly
/// the order the reference does.
#[test]
fn heaviest_overlays_parallel_pass() {
    for p in [
        "Telek - Slow Shift Matrix (bb4.5).fnp",
        "Idiot & Rovastar - Altars Of Madness 2 (X42 Mix).fnp",
        "Lekernel - The psychedelic drunken boat.fnp",
    ] {
        compare(p, 512, 40);
    }
    compare("Telek - Slow Shift Matrix (bb4.5).fnp", 2048, 8);
}

/// The 10/10/10 smooth-mode format: GPU and CPU reference must agree bit
/// for bit (same random rounding hash, same blends), with waves, borders,
/// motion vectors, echo, image and camera layers, softening and the OSD.
#[test]
fn deep_format_matches() {
    let deep = Options {
        deep: Some(0.4),
        ..Default::default()
    };
    for p in [
        "Geiss - Tornado.fnp",
        "Telek - Slow Shift Matrix (bb4.5).fnp",
        "Philpraxis - Eight bit starfield.fnp",
        "Geiss - Shift.fnp",
        "Lekernel - Star Ballet.fnp",
    ] {
        compare_full(p, 512, 30, None, deep);
    }
    compare_full(
        "Lekernel - Pulsating photography.fnp",
        512,
        20,
        Some("m_logo.png"),
        deep,
    );
    compare_full(
        "Geiss - Tornado.fnp",
        1024,
        12,
        None,
        Options {
            soften: true,
            osd: true,
            aspect: Aspect::Fit43,
            deep: Some(0.4),
            size: Some((800, 450)),
        },
    );
}

/// Smooth mode's in-between frame at t = 1 must be exactly the next
/// frame's warp: then the display moves continuously into the next real
/// frame. Two engines run the same frames; at the end one draws the next
/// frame (without its overlay and feedback layers) and the other shows
/// `render_between` of the previous plan with the full next warp. The
/// screens must be identical.
#[test]
fn in_between_at_t1_is_the_next_frame() {
    for preset in [
        "Geiss - Tornado.fnp",
        "Telek - Slow Shift Matrix (bb4.5).fnp",
    ] {
        let (w, h) = (640, 480);
        let (Some(mut a), Some(mut b)) =
            (gpu(512, w, h, Depth::Deep30), gpu(512, w, h, Depth::Deep30))
        else {
            return;
        };
        let path = format!("{}/../../presets/{preset}", env!("CARGO_MANIFEST_DIR"));
        let src = String::from_utf8_lossy(&std::fs::read(&path).unwrap()).into_owned();
        let mut program = Program::new(parse(&src).unwrap(), MathMode::Pfpu);
        let mut planner = Planner::new(512);
        planner.set_depth(Depth::Deep30);
        planner.set_output(w, h, Aspect::Stretch);
        let mut analyzer = Analyzer::new();
        let mut mesh = Mesh::default();
        let mut plan = FramePlan::default();
        let mut shown = FramePlan::default();
        for frame in 0..25 {
            let au = audio(frame);
            let l = analyzer.analyze(&au);
            let v = program.eval_frame(&FrameInputs {
                time: frame as f32 / 24.0,
                frame: frame as f32,
                bass: l.bass,
                mid: l.mid,
                treb: l.treb,
                bass_att: l.bass_att,
                mid_att: l.mid_att,
                treb_att: l.treb_att,
                ..Default::default()
            });
            program.eval_mesh(&v, 512, &mut mesh);
            std::mem::swap(&mut plan, &mut shown);
            planner.plan(&v, &mesh, &au, &mut plan);
            if frame < 24 {
                a.render(&plan);
                b.render(&plan);
            }
        }
        // `plan` is frame 24 (next), `shown` frame 23 (drawn last).
        let mut next = plan.clone();
        next.overlay.clear();
        next.jobs.retain(|j| j.target == mm_engine::Target::Screen);
        // The screen jobs must be the same for the comparison.
        let mut view = shown.clone();
        view.jobs = next.jobs.clone();
        view.clear_screen = next.clear_screen;
        view.wrap = next.wrap;
        view.seed = next.seed;
        a.render(&next);
        b.render_between(&view, &next.mesh, next.brightness, next.hw_floor);
        let (sa, sb) = (a.read_screen(), b.read_screen());
        let differ = sa.iter().zip(&sb).filter(|(x, y)| x != y).count();
        assert_eq!(differ, 0, "{preset}: {differ} pixels differ");
    }
}
