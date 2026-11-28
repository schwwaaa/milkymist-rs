//! Pictures for the image and video layers.
//!
//! Two different conversions to RGB565 existed on the Milkymist, and they
//! look different, so both are reproduced:
//!
//! * **Patch images** (`imagefile1=…`) were decoded with libpng/libjpeg and
//!   converted with Floyd–Steinberg error diffusion
//!   (`flickernoise/src/pixbuf/dither.c`). Alpha channels were ignored.
//! * **Camera frames** were converted in hardware by plain truncation of
//!   8-bit RGB (`milkymist/cores/bt656cap/rtl/bt656cap_colorspace.v`:
//!   `{r[7:3], g[7:2], b[7:3]}`), one 720×288 PAL field per frame.

use crate::pixel::pack;
use std::path::Path;

/// Width of a captured camera field.
pub const VIDEO_W: u32 = 720;
/// Height of a captured camera field (one PAL field).
pub const VIDEO_H: u32 = 288;

/// An RGB565 picture, one pixel per `u32`.
#[derive(Clone, Debug, PartialEq)]
pub struct Picture {
    pub width: u32,
    pub height: u32,
    /// RGB565 pixels as the Milkymist had them (dithered or truncated).
    pub pixels: Vec<u32>,
    /// The 8-bit source, when there is one: used by the Deep30 format,
    /// which needs no dithering.
    pub rgb: Option<Vec<u8>>,
}

impl Picture {
    /// The pixels in the given engine format.
    pub fn pixels_in(&self, depth: crate::pixel::Depth) -> std::borrow::Cow<'_, [u32]> {
        use crate::pixel::Depth;
        match (depth, &self.rgb) {
            (Depth::Rgb565, _) => std::borrow::Cow::Borrowed(&self.pixels),
            (Depth::Deep30, Some(rgb)) => std::borrow::Cow::Owned(
                rgb.chunks_exact(3)
                    .map(|p| depth.from_rgb8([p[0], p[1], p[2]]))
                    .collect(),
            ),
            (Depth::Deep30, None) => {
                std::borrow::Cow::Owned(self.pixels.iter().map(|&c| depth.from_565(c)).collect())
            }
        }
    }
}

/// Errors loading a picture.
#[derive(Debug)]
pub enum ImageError {
    Io(std::io::Error),
    Png(png::DecodingError),
    Jpeg(jpeg_decoder::Error),
    Unsupported(String),
}

impl std::fmt::Display for ImageError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            ImageError::Io(e) => write!(f, "{e}"),
            ImageError::Png(e) => write!(f, "PNG: {e}"),
            ImageError::Jpeg(e) => write!(f, "JPEG: {e}"),
            ImageError::Unsupported(s) => write!(f, "unsupported image: {s}"),
        }
    }
}

impl std::error::Error for ImageError {}

/// 8-bit RGB pixels, row-major.
#[derive(Clone, Debug)]
pub struct Rgb8 {
    pub width: u32,
    pub height: u32,
    pub data: Vec<u8>,
}

impl Rgb8 {
    /// Decode a PNG or JPEG file (chosen by its contents, not its name).
    /// Alpha is dropped, as on the Milkymist. Unlike the original, which
    /// only accepted 8-bit RGB/RGBA PNGs, grey and palette PNGs are expanded.
    pub fn load(path: &Path) -> Result<Rgb8, ImageError> {
        let bytes = std::fs::read(path).map_err(ImageError::Io)?;
        if bytes.starts_with(b"\x89PNG") {
            Self::decode_png(&bytes)
        } else if bytes.starts_with(&[0xff, 0xd8]) {
            Self::decode_jpeg(&bytes)
        } else {
            Err(ImageError::Unsupported(format!(
                "{} is not PNG or JPEG",
                path.display()
            )))
        }
    }

    fn decode_png(bytes: &[u8]) -> Result<Rgb8, ImageError> {
        let mut decoder = png::Decoder::new(std::io::Cursor::new(bytes));
        decoder.set_transformations(png::Transformations::normalize_to_color8());
        let mut reader = decoder.read_info().map_err(ImageError::Png)?;
        let mut buf = vec![0; reader.output_buffer_size()];
        let info = reader.next_frame(&mut buf).map_err(ImageError::Png)?;
        let (w, h) = (info.width, info.height);
        let src = &buf[..info.buffer_size()];
        let channels = match info.color_type {
            png::ColorType::Grayscale => 1,
            png::ColorType::GrayscaleAlpha => 2,
            png::ColorType::Rgb => 3,
            png::ColorType::Rgba => 4,
            png::ColorType::Indexed => {
                return Err(ImageError::Unsupported("unexpanded palette".into()))
            }
        };
        let mut data = Vec::with_capacity((w * h * 3) as usize);
        for px in src.chunks_exact(channels) {
            if channels <= 2 {
                data.extend_from_slice(&[px[0], px[0], px[0]]);
            } else {
                data.extend_from_slice(&px[..3]);
            }
        }
        Ok(Rgb8 {
            width: w,
            height: h,
            data,
        })
    }

    fn decode_jpeg(bytes: &[u8]) -> Result<Rgb8, ImageError> {
        let mut decoder = jpeg_decoder::Decoder::new(std::io::Cursor::new(bytes));
        let pixels = decoder.decode().map_err(ImageError::Jpeg)?;
        let info = decoder
            .info()
            .ok_or_else(|| ImageError::Unsupported("no JPEG info".into()))?;
        let (w, h) = (info.width as u32, info.height as u32);
        let data = match info.pixel_format {
            jpeg_decoder::PixelFormat::RGB24 => pixels,
            jpeg_decoder::PixelFormat::L8 => pixels.iter().flat_map(|&l| [l, l, l]).collect(),
            other => {
                return Err(ImageError::Unsupported(format!(
                    "JPEG pixel format {other:?}"
                )))
            }
        };
        Ok(Rgb8 {
            width: w,
            height: h,
            data,
        })
    }

    /// Resample to `w × h` with bilinear filtering (used to fit any picture
    /// into the 720×288 camera field).
    pub fn resized(&self, w: u32, h: u32) -> Rgb8 {
        let mut data = Vec::with_capacity((w * h * 3) as usize);
        let sx = self.width as f32 / w as f32;
        let sy = self.height as f32 / h as f32;
        let at =
            |x: u32, y: u32, c: usize| self.data[((y * self.width + x) * 3) as usize + c] as f32;
        for y in 0..h {
            let fy = ((y as f32 + 0.5) * sy - 0.5).clamp(0.0, (self.height - 1) as f32);
            let (y0, ty) = (fy as u32, fy.fract());
            let y1 = (y0 + 1).min(self.height - 1);
            for x in 0..w {
                let fx = ((x as f32 + 0.5) * sx - 0.5).clamp(0.0, (self.width - 1) as f32);
                let (x0, tx) = (fx as u32, fx.fract());
                let x1 = (x0 + 1).min(self.width - 1);
                for c in 0..3 {
                    let top = at(x0, y0, c) * (1.0 - tx) + at(x1, y0, c) * tx;
                    let bot = at(x0, y1, c) * (1.0 - tx) + at(x1, y1, c) * tx;
                    data.push((top * (1.0 - ty) + bot * ty).round() as u8);
                }
            }
        }
        Rgb8 {
            width: w,
            height: h,
            data,
        }
    }
}

impl Picture {
    /// Load a patch image the way Flickernoise did (decode + dither).
    pub fn load_patch_image(path: &Path) -> Result<Picture, ImageError> {
        Ok(Self::dithered(&Rgb8::load(path)?))
    }

    /// Floyd–Steinberg to RGB565, an exact port of `pixbuf_dither()`.
    /// Channels are held as 8.16 fixed point; the error is spread with
    /// arithmetic shifts, in scan order, exactly as the C code does.
    pub fn dithered(img: &Rgb8) -> Picture {
        let (w, h) = (img.width as usize, img.height as usize);
        let mut pic: Vec<i32> = img.data.iter().map(|&v| (v as i32) << 16).collect();
        const RB_MAX: i32 = 0x00f8_0000;
        const G_MAX: i32 = 0x00fc_0000;
        let quantize = |old: i32, max: i32| -> i32 {
            if old > max {
                max
            } else if old > 0 {
                old & max
            } else {
                0
            }
        };
        for y in 0..h {
            for x in 0..w {
                let o = 3 * (w * y + x);
                let mut qe = [0i32; 3];
                for c in 0..3 {
                    let max = if c == 1 { G_MAX } else { RB_MAX };
                    let old = pic[o + c];
                    let new = quantize(old, max);
                    pic[o + c] = new;
                    qe[c] = old - new;
                }
                for c in 0..3 {
                    if x + 1 < w {
                        pic[o + 3 + c] += (qe[c] * 7) >> 4;
                    }
                    if y + 1 < h {
                        let below = o + 3 * w;
                        if x > 0 {
                            pic[below - 3 + c] += (qe[c] * 3) >> 4;
                        }
                        pic[below + c] += (qe[c] * 5) >> 4;
                        if x + 1 < w {
                            pic[below + 3 + c] += qe[c] >> 4;
                        }
                    }
                }
            }
        }
        // MAKERGB565N on the top byte of each channel.
        let pixels = pic
            .chunks_exact(3)
            .map(|p| {
                let (r, g, b) = (
                    (p[0] >> 16) as u32 & 0xff,
                    (p[1] >> 16) as u32 & 0xff,
                    (p[2] >> 16) as u32 & 0xff,
                );
                pack(r >> 3, g >> 2, b >> 3)
            })
            .collect();
        Picture {
            width: img.width,
            height: img.height,
            pixels,
            rgb: Some(img.data.clone()),
        }
    }

    /// Convert by truncation, as the camera capture hardware did.
    pub fn truncated(img: &Rgb8) -> Picture {
        let pixels = img
            .data
            .chunks_exact(3)
            .map(|p| pack(p[0] as u32 >> 3, p[1] as u32 >> 2, p[2] as u32 >> 3))
            .collect();
        Picture {
            width: img.width,
            height: img.height,
            pixels,
            rgb: Some(img.data.clone()),
        }
    }

    /// A camera field from any picture: resized to 720×288, truncated.
    pub fn camera_field(img: &Rgb8) -> Picture {
        Self::truncated(&img.resized(VIDEO_W, VIDEO_H))
    }
}

/// Load every image a patch declares. Relative names are resolved against
/// `base_dir` (the preset's folder, as Flickernoise did). The result is
/// indexed by 0-based slot; a file that fails to load becomes `None` and its
/// error is returned alongside, so a missing image never stops a patch.
pub fn load_patch_images(
    patch: &fnp::Patch,
    base_dir: &Path,
) -> (Vec<Option<Picture>>, Vec<String>) {
    let count = patch
        .images
        .iter()
        .map(|i| i.slot as usize)
        .max()
        .unwrap_or(0);
    let mut out = vec![None; count];
    let mut errors = Vec::new();
    for img in &patch.images {
        let path = Path::new(&img.path);
        let full = if path.is_absolute() {
            path.to_path_buf()
        } else {
            base_dir.join(path)
        };
        match Picture::load_patch_image(&full) {
            Ok(p) => out[img.slot as usize - 1] = Some(p),
            Err(e) => errors.push(format!("{}: {e}", full.display())),
        }
    }
    (out, errors)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn presets_dir() -> std::path::PathBuf {
        Path::new(env!("CARGO_MANIFEST_DIR")).join("../../presets")
    }

    #[test]
    fn loads_the_shipped_images() {
        let logo = Picture::load_patch_image(&presets_dir().join("m_logo.png")).unwrap();
        let stars = Picture::load_patch_image(&presets_dir().join("pleiades.jpg")).unwrap();
        assert!(logo.width > 0 && logo.pixels.iter().any(|&p| p != 0));
        assert!(stars.width > 0 && stars.pixels.iter().any(|&p| p != 0));
    }

    #[test]
    fn dither_keeps_flat_565_colours_exact_and_spreads_error() {
        // A colour exactly representable in 565 must come through unchanged.
        let flat = Rgb8 {
            width: 4,
            height: 2,
            data: [248u8, 252, 8].repeat(8),
        };
        assert!(Picture::dithered(&flat)
            .pixels
            .iter()
            .all(|&p| p == pack(31, 63, 1)));
        // Mid-level grey 4/8 of a red step: dithering alternates levels so the
        // average is preserved, where truncation would always round down.
        let grey = Rgb8 {
            width: 32,
            height: 32,
            data: [4u8, 0, 0].repeat(32 * 32),
        };
        let d = Picture::dithered(&grey);
        let lit = d.pixels.iter().filter(|&&p| p != 0).count();
        assert!((300..=724).contains(&lit), "{lit} of 1024 lit");
        assert!(Picture::truncated(&grey).pixels.iter().all(|&p| p == 0));
    }

    #[test]
    fn camera_field_is_720_by_288() {
        let img = Rgb8 {
            width: 2,
            height: 2,
            data: vec![255; 12],
        };
        let f = Picture::camera_field(&img);
        assert_eq!((f.width, f.height, f.pixels.len()), (720, 288, 720 * 288));
        assert!(f.pixels.iter().all(|&p| p == 0xffff));
    }
}
