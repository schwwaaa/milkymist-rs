//! Camera stand-ins: a still image, or a folder of numbered frames played
//! one per video frame (looping). Make a folder from a movie with
//! `ffmpeg -i clip.mov -vf fps=24 frames/%05d.png`.

use mm_engine::{Picture, Rgb8};
use std::path::{Path, PathBuf};

pub enum VideoSource {
    Still(Picture),
    Frames { files: Vec<PathBuf>, next: usize },
}

impl VideoSource {
    pub fn open(path: &Path) -> Result<Self, String> {
        if path.is_dir() {
            let mut files: Vec<PathBuf> = std::fs::read_dir(path)
                .map_err(|e| e.to_string())?
                .filter_map(|e| e.ok().map(|e| e.path()))
                .filter(|p| {
                    p.extension().and_then(|e| e.to_str()).is_some_and(|e| {
                        matches!(e.to_ascii_lowercase().as_str(), "png" | "jpg" | "jpeg")
                    })
                })
                .collect();
            files.sort();
            if files.is_empty() {
                return Err(format!("{} contains no .png/.jpg frames", path.display()));
            }
            Ok(VideoSource::Frames { files, next: 0 })
        } else {
            let img = Rgb8::load(path).map_err(|e| format!("{}: {e}", path.display()))?;
            Ok(VideoSource::Still(Picture::camera_field(&img)))
        }
    }

    /// The field for the next video frame. For stills, returns the picture
    /// only the first time (it never changes).
    pub fn next(&mut self, first: bool) -> Option<Result<Picture, String>> {
        match self {
            VideoSource::Still(p) => first.then(|| Ok(p.clone())),
            VideoSource::Frames { files, next } => {
                let path = &files[*next % files.len()];
                *next += 1;
                Some(
                    Rgb8::load(path)
                        .map(|i| Picture::camera_field(&i))
                        .map_err(|e| format!("{}: {e}", path.display())),
                )
            }
        }
    }
}
