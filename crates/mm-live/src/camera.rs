//! Live camera input.
//!
//! On macOS frames come from AVFoundation through `macos_camera.m` (taken
//! from Junkpile example 14) as 32-bit BGRA, typically 640×480 at up to 30
//! fps. Each frame is converted to a Milkymist camera field (720×288,
//! truncated to RGB565, see `mm_engine::images`) on the capture thread, and
//! the runtime picks up the newest one each video frame.
//!
//! Other platforms have no live camera in this version; use a video file or
//! frame folder instead ([`crate::video_source`]).

use mm_engine::Picture;

/// A camera the user can choose.
#[derive(Clone, Debug, serde::Serialize)]
pub struct CameraInfo {
    pub index: usize,
    pub name: String,
}

// `--cfg mm_check_macos` type-checks this module on other systems (CI);
// it cannot link there.
#[cfg(any(target_os = "macos", mm_check_macos))]
mod platform {
    use super::CameraInfo;
    use mm_engine::{Picture, Rgb8};
    use std::ffi::{c_char, c_void};
    use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
    use std::sync::Mutex;

    type FrameCallback = unsafe extern "C" fn(*const u8, usize, u32, u32, usize, f64, *mut c_void);

    unsafe extern "C" {
        fn jp_avf_request_access();
        fn jp_avf_authorization_status() -> i32;
        fn jp_avf_camera_count() -> usize;
        fn jp_avf_camera_name(index: usize, buffer: *mut c_char, capacity: usize) -> usize;
        fn jp_avf_start_camera(
            index: usize,
            profile: i32,
            callback: FrameCallback,
            context: *mut c_void,
            error_buffer: *mut c_char,
            error_capacity: usize,
        ) -> i32;
        fn jp_avf_stop_camera();
    }

    /// Shared between the capture queue and the runtime.
    pub struct Shared {
        accepting: AtomicBool,
        sequence: AtomicU64,
        latest: Mutex<Option<Picture>>,
    }

    unsafe extern "C" fn on_frame(
        bytes: *const u8,
        length: usize,
        width: u32,
        height: u32,
        bytes_per_row: usize,
        _pts: f64,
        context: *mut c_void,
    ) {
        let _ = std::panic::catch_unwind(|| {
            if bytes.is_null() || context.is_null() || width == 0 || height == 0 {
                return;
            }
            // SAFETY: context is the leaked `Shared` passed to start(); it is never freed.
            let shared = unsafe { &*(context as *const Shared) };
            if !shared.accepting.load(Ordering::Acquire) {
                return;
            }
            let row = width as usize * 4;
            if bytes_per_row < row || length < bytes_per_row * height as usize {
                return;
            }
            // SAFETY: AVFoundation guarantees `length` readable bytes while the buffer is locked.
            let src = unsafe { std::slice::from_raw_parts(bytes, length) };
            let mut data = Vec::with_capacity((width * height * 3) as usize);
            for y in 0..height as usize {
                let line = &src[y * bytes_per_row..y * bytes_per_row + row];
                for px in line.chunks_exact(4) {
                    data.extend_from_slice(&[px[2], px[1], px[0]]); // BGRA → RGB
                }
            }
            let field = Picture::camera_field(&Rgb8 {
                width,
                height,
                data,
            });
            if let Ok(mut l) = shared.latest.lock() {
                *l = Some(field);
            }
            shared.sequence.fetch_add(1, Ordering::AcqRel);
        });
    }

    pub fn permission() -> &'static str {
        // SAFETY: plain C call without arguments.
        match unsafe { jp_avf_authorization_status() } {
            0 => "notDetermined",
            1 => "restricted",
            2 => "denied",
            3 => "authorized",
            _ => "unknown",
        }
    }

    pub fn request_permission() {
        // SAFETY: plain C call without arguments.
        unsafe { jp_avf_request_access() }
    }

    pub fn list() -> Vec<CameraInfo> {
        // SAFETY: indices are below the count; the buffer is large enough and NUL-terminated by the callee.
        unsafe {
            (0..jp_avf_camera_count())
                .map(|i| {
                    let mut buf = [0 as c_char; 256];
                    jp_avf_camera_name(i, buf.as_mut_ptr(), buf.len());
                    let name = std::ffi::CStr::from_ptr(buf.as_ptr())
                        .to_string_lossy()
                        .into_owned();
                    CameraInfo { index: i, name }
                })
                .collect()
        }
    }

    pub struct Camera {
        shared: &'static Shared,
    }

    impl Camera {
        pub fn start(index: usize) -> Result<Camera, String> {
            // Leaked on purpose: the capture queue may still deliver a frame
            // after stop, so the context must outlive every callback. One small
            // allocation per camera start.
            let shared: &'static Shared = Box::leak(Box::new(Shared {
                accepting: AtomicBool::new(true),
                sequence: AtomicU64::new(0),
                latest: Mutex::new(None),
            }));
            let mut err = [0 as c_char; 512];
            // SAFETY: callback and context stay valid for the program's lifetime.
            let rc = unsafe {
                jp_avf_start_camera(
                    index,
                    0, // 640×480 low-latency profile
                    on_frame,
                    shared as *const Shared as *mut c_void,
                    err.as_mut_ptr(),
                    err.len(),
                )
            };
            if rc != 0 {
                shared.accepting.store(false, Ordering::Release);
                // SAFETY: the callee NUL-terminates the error buffer.
                let msg = unsafe { std::ffi::CStr::from_ptr(err.as_ptr()) }
                    .to_string_lossy()
                    .into_owned();
                return Err(if msg.is_empty() {
                    format!("camera error {rc}")
                } else {
                    msg
                });
            }
            Ok(Camera { shared })
        }

        pub fn latest(&self, after: u64) -> Option<(u64, Picture)> {
            let seq = self.shared.sequence.load(Ordering::Acquire);
            if seq == after {
                return None;
            }
            let pic = self.shared.latest.lock().ok()?.clone()?;
            Some((seq, pic))
        }
    }

    impl Drop for Camera {
        fn drop(&mut self) {
            self.shared.accepting.store(false, Ordering::Release);
            // SAFETY: plain C call without arguments.
            unsafe { jp_avf_stop_camera() }
        }
    }
}

#[cfg(not(any(target_os = "macos", mm_check_macos)))]
mod platform {
    use super::CameraInfo;
    use mm_engine::Picture;

    pub fn permission() -> &'static str {
        "unsupported"
    }
    pub fn request_permission() {}
    pub fn list() -> Vec<CameraInfo> {
        Vec::new()
    }
    pub struct Camera;
    impl Camera {
        pub fn start(_index: usize) -> Result<Camera, String> {
            Err("live camera is implemented for macOS only in this version; use a video file or frame folder".into())
        }
        pub fn latest(&self, _after: u64) -> Option<(u64, Picture)> {
            None
        }
    }
}

/// Camera permission state: `authorized`, `denied`, `notDetermined`,
/// `restricted`, or `unsupported` (not macOS).
pub fn permission() -> &'static str {
    platform::permission()
}

/// Ask the OS for camera access (macOS shows a prompt once).
pub fn request_permission() {
    platform::request_permission()
}

/// Cameras that can be opened.
pub fn list() -> Vec<CameraInfo> {
    platform::list()
}

/// A running camera; stops when dropped.
pub struct Camera(platform::Camera);

impl Camera {
    pub fn start(index: usize) -> Result<Camera, String> {
        platform::Camera::start(index).map(Camera)
    }

    /// The newest field if it is newer than sequence number `after`.
    pub fn latest(&self, after: u64) -> Option<(u64, Picture)> {
        self.0.latest(after)
    }
}
