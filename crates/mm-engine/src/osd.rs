//! On-screen display picture (`flickernoise/src/renderer/osd.c`).
//!
//! The Milkymist showed patch names and messages in a 600×82 black box with
//! rounded corners, 20 px above the bottom of the screen, blended at alpha
//! 40/63 so the visuals show through. The corners are cut with the TMU's
//! chroma key: corner pixels are painted pure blue (`0x001f`) and the TMU
//! skips them.
//!
//! The original used Bitstream Vera Sans at 20 px; we embed DejaVu Sans,
//! which is derived from Vera (license: `data/DejaVu-LICENSE.txt`).

use crate::images::Picture;
use crate::pixel::pack;
use crate::plan::{OSD_H, OSD_W};

/// Colour that the TMU treats as transparent for the OSD.
pub const OSD_CHROMAKEY: u32 = 0x001f;
const OSD_CORNER: u32 = 15;

fn font() -> &'static fontdue::Font {
    use std::sync::OnceLock;
    static FONT: OnceLock<fontdue::Font> = OnceLock::new();
    FONT.get_or_init(|| {
        fontdue::Font::from_bytes(
            include_bytes!("../data/DejaVuSans.ttf") as &[u8],
            fontdue::FontSettings::default(),
        )
        .expect("embedded DejaVu Sans")
    })
}

/// Render the OSD box with `text`. `scale` multiplies every dimension
/// (1 at 640×480 output; 2 at 1080p; 4 at 4K).
pub fn osd_picture(text: &str, scale: u32) -> Picture {
    let s = scale.max(1);
    let (w, h, corner) = (OSD_W * s, OSD_H * s, OSD_CORNER * s);
    let mut px = vec![0u32; (w * h) as usize];

    // Rounded corners: the same circle as osd.c, scaled.
    for i in 0..corner {
        let fi = i as f32;
        let fc = corner as f32;
        let d = (fc - (2.0 * fc * fi - fi * fi).sqrt()) as u32;
        for x in 0..d.min(w) {
            for (cx, cy) in [
                (x, i),
                (w - 1 - x, i),
                (x, h - 1 - i),
                (w - 1 - x, h - 1 - i),
            ] {
                px[(cy * w + cx) as usize] = OSD_CHROMAKEY;
            }
        }
    }

    // Text, white, anti-aliased, starting at (corner, corner).
    let f = font();
    let size = 20.0 * s as f32;
    let ascent = f
        .horizontal_line_metrics(size)
        .map_or(size * 0.8, |m| m.ascent);
    let baseline = corner as f32 + ascent;
    let mut pen = corner as f32;
    for ch in text.chars() {
        let (m, bitmap) = f.rasterize(ch, size);
        let gx = (pen + m.xmin as f32).round() as i32;
        let gy = (baseline - m.height as f32 - m.ymin as f32).round() as i32;
        for row in 0..m.height {
            for col in 0..m.width {
                let cov = bitmap[row * m.width + col] as u32;
                let (x, y) = (gx + col as i32, gy + row as i32);
                if cov == 0 || x < 0 || y < 0 || x >= (w - corner) as i32 || y >= h as i32 {
                    continue;
                }
                let i = (y as u32 * w + x as u32) as usize;
                if px[i] == OSD_CHROMAKEY {
                    continue;
                }
                px[i] = pack(cov * 31 / 255, cov * 63 / 255, cov * 31 / 255);
            }
        }
        pen += m.advance_width;
        if pen > (w - corner) as f32 {
            break;
        }
    }
    Picture {
        width: w,
        height: h,
        pixels: px,
        // Expanded from RGB565 so the chroma-key colour maps exactly.
        rgb: None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn box_corners_and_text() {
        let p = osd_picture("Geiss - Tornado", 1);
        assert_eq!((p.width, p.height), (600, 82));
        assert_eq!(p.pixels[0], OSD_CHROMAKEY); // top-left corner cut
        assert_eq!(
            p.pixels[(41 * 600 + 300) as usize] & 0xffff,
            p.pixels[(41 * 600 + 300) as usize]
        );
        let lit = p
            .pixels
            .iter()
            .filter(|&&c| c != 0 && c != OSD_CHROMAKEY)
            .count();
        assert!(lit > 500, "text should be drawn ({lit} px)");
        let p2 = osd_picture("x", 2);
        assert_eq!((p2.width, p2.height), (1200, 164));
    }
}
