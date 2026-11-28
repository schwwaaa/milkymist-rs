//! Preset library: find `.fnp` files in folders.

use serde::Serialize;
use std::path::{Path, PathBuf};

/// One preset file.
#[derive(Clone, Debug, Serialize, PartialEq, Eq)]
#[serde(rename_all = "camelCase")]
pub struct PresetEntry {
    pub path: PathBuf,
    /// File name without `.fnp`, e.g. "Geiss - Tornado".
    pub name: String,
    /// Sub-folder relative to the library root ("" at the top).
    pub folder: String,
    /// Uses the camera (`video_a`).
    pub camera: bool,
    /// Uses image files.
    pub images: bool,
    /// Reads DMX inputs (`idmx1`–`idmx8`): needs Art-Net input to animate fully.
    pub dmx: bool,
}

/// Which inputs a preset needs beyond audio: (camera, images, DMX).
/// Every preset takes MIDI and OSC through the control list, so those are
/// not tags.
fn tags(src: &str) -> (bool, bool, bool) {
    (
        src.contains("video_a"),
        src.contains("imagefile"),
        src.contains("idmx"),
    )
}

/// All presets under `root`, sorted by folder then name.
pub fn scan(root: &Path) -> Vec<PresetEntry> {
    fn walk(root: &Path, dir: &Path, out: &mut Vec<PresetEntry>) {
        let Ok(rd) = std::fs::read_dir(dir) else {
            return;
        };
        for e in rd.flatten() {
            let path = e.path();
            if path.is_dir() {
                walk(root, &path, out);
            } else if path
                .extension()
                .is_some_and(|x| x.eq_ignore_ascii_case("fnp"))
            {
                let src = std::fs::read(&path)
                    .map(|b| String::from_utf8_lossy(&b).into_owned())
                    .unwrap_or_default();
                let (camera, images, dmx) = tags(&src);
                let folder = path
                    .parent()
                    .and_then(|p| p.strip_prefix(root).ok())
                    .map(|p| p.to_string_lossy().into_owned())
                    .unwrap_or_default();
                out.push(PresetEntry {
                    name: path
                        .file_stem()
                        .map(|s| s.to_string_lossy().into_owned())
                        .unwrap_or_default(),
                    path: path.clone(),
                    folder,
                    camera,
                    images,
                    dmx,
                });
            }
        }
    }
    let mut out = Vec::new();
    walk(root, root, &mut out);
    out.sort_by(|a, b| {
        (a.folder.as_str(), a.name.to_lowercase()).cmp(&(b.folder.as_str(), b.name.to_lowercase()))
    });
    out
}

/// Name shown for a preset path.
pub fn display_name(path: &Path) -> String {
    path.file_stem()
        .map(|s| s.to_string_lossy().into_owned())
        .unwrap_or_else(|| "untitled".into())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn scans_shipped_presets() {
        let root = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets");
        let all = scan(&root);
        assert_eq!(all.len(), 123);
        assert!(all
            .iter()
            .any(|p| p.name == "Geiss - Tornado" && p.folder.is_empty()));
        assert!(all.iter().filter(|p| p.camera).count() >= 17);
    }
}
