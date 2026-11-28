//! Print statement counts per preset: `cargo run -p fnp --example stats -- presets/*.fnp`
fn main() {
    for path in std::env::args().skip(1) {
        let src = String::from_utf8_lossy(&std::fs::read(&path).unwrap()).into_owned();
        match fnp::parse(&src) {
            Ok(p) => println!(
                "{:>3} pf {:>3} pv {:?} midi={} img={}  {}",
                p.per_frame.len(),
                p.per_vertex.len(),
                p.style,
                p.midi_devices.len(),
                p.images.len(),
                path
            ),
            Err(e) => println!("ERR {e}  {path}"),
        }
    }
}
