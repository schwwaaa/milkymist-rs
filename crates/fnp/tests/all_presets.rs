//! Every preset shipped with Flickernoise must parse, compile and evaluate.
//!
//! The original compiler accepted all of them, so a failure here is a bug
//! in this port.

use fnp::{parse, FrameInputs, MathMode, Mesh, Program};
use std::path::{Path, PathBuf};

fn presets() -> Vec<PathBuf> {
    fn walk(dir: &Path, out: &mut Vec<PathBuf>) {
        for entry in std::fs::read_dir(dir).unwrap() {
            let path = entry.unwrap().path();
            if path.is_dir() {
                walk(&path, out);
            } else if path.extension().is_some_and(|e| e == "fnp") {
                out.push(path);
            }
        }
    }
    let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
    let mut out = Vec::new();
    walk(&root, &mut out);
    out.sort();
    out
}

#[test]
fn every_preset_parses_and_runs() {
    let list = presets();
    assert_eq!(list.len(), 123, "expected the full Flickernoise preset set");
    let mut failures = Vec::new();
    for path in &list {
        let src = String::from_utf8_lossy(&std::fs::read(path).unwrap()).into_owned();
        match parse(&src) {
            Ok(patch) => {
                let mut p = Program::new(patch, MathMode::Pfpu);
                let mut mesh = Mesh::default();
                for frame in 0..3 {
                    let inputs = FrameInputs {
                        time: frame as f32 / 24.0,
                        frame: frame as f32,
                        bass: 1.0,
                        mid: 1.0,
                        treb: 1.0,
                        bass_att: 1.0,
                        mid_att: 1.0,
                        treb_att: 1.0,
                        ..Default::default()
                    };
                    let f = p.eval_frame(&inputs);
                    p.eval_mesh(&f, 512, &mut mesh);
                }
            }
            Err(e) => failures.push(format!("{}: {e}", path.display())),
        }
    }
    assert!(
        failures.is_empty(),
        "{} presets failed:\n{}",
        failures.len(),
        failures.join("\n")
    );
}
