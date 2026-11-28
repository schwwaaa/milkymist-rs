// Builds the AVFoundation camera bridge on macOS (from Junkpile example 14).
fn main() {
    #[cfg(target_os = "macos")]
    {
        cc::Build::new()
            .file("src/macos_camera.m")
            .flag("-fobjc-arc")
            .flag("-std=gnu11")
            .compile("mm_avfoundation_camera");
        println!("cargo:rustc-link-lib=framework=AVFoundation");
        println!("cargo:rustc-link-lib=framework=CoreMedia");
        println!("cargo:rustc-link-lib=framework=CoreVideo");
        println!("cargo:rustc-link-lib=framework=Foundation");
        println!("cargo:rerun-if-changed=src/macos_camera.m");
    }
}
