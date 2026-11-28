// Draw the overlay (waveforms, borders, motion vectors) into the feedback
// image: the line routine of line.c, evaluated per pixel.
//
// The CPU turns each drawing command into a shape (overlay::gpu_shapes) and
// lists, per 16×16 tile, the shapes that may touch it, in drawing order
// (overlay::bin_shapes). One workgroup runs per tile that has shapes; each
// invocation is one pixel, walks the tile's list in order and blends every
// shape that covers it — the same writes, in the same order, as the
// reference rasteriser, because a thick Bresenham line covers a pixel at
// most once and whether it does follows from the pixel's coordinates:
//
//   after i steps along the long axis, the short-axis offset is
//   floor((2·minor·i + len) / (2·len))     (closed form of Bresenham)
//
// and each step draws `wid` pixels across the line, centred on that offset.

struct Params {
    size: u32,
    tiles_x: u32,
    active_count: u32,
    _pad: u32,
}

struct Shape {
    kind: u32,
    a: u32,
    b: u32,
    c: u32,
    d: u32,
    e: u32,
    color: u32,
    mode: u32,
}

@group(0) @binding(0) var<uniform> p: Params;
@group(0) @binding(1) var<storage, read> shapes: array<Shape>;
@group(0) @binding(2) var<storage, read_write> fb: array<u32>;
@group(0) @binding(3) var<storage, read> offsets: array<u32>;
@group(0) @binding(4) var<storage, read> items: array<u32>;
@group(0) @binding(5) var<storage, read> active_tiles: array<u32>;

fn covers(s: Shape, px: i32, py: i32) -> bool {
    if (s.kind == 0u) {
        return px >= i32(s.a) && px <= i32(s.c) && py >= i32(s.b) && py <= i32(s.d);
    }
    var major = px;
    var minor_c = py;
    var sa = i32(s.a);
    var sb = i32(s.b);
    if (s.kind == 2u) {
        major = py;
        minor_c = px;
        sa = i32(s.b);
        sb = i32(s.a);
    }
    let len = i32(s.c);
    let i = major - sa;
    if (i < 0 || i > len) {
        return false;
    }
    let dash = i32(s.e >> 17u);
    if (dash != 0 && ((i + 1) / dash) % 2 != 0) {
        return false;
    }
    var n = 0;
    if (len != 0) {
        n = (2 * i32(s.d) * i + len) / (2 * len);
    }
    var center = sb + n;
    if (((s.e >> 16u) & 1u) != 0u) {
        center = sb - n;
    }
    let wid = i32(s.e & 0xffffu);
    let ws = center - (wid >> 1);
    return minor_c >= ws && minor_c < ws + wid;
}

// setpixel_* in line.c (pixel::line_pixel_d).
fn blend(src_c: u32, dst_c: u32, mode: u32) -> u32 {
    let s = unpack(src_c);
    let d = unpack(dst_c);
    let alpha = mode & 0x7fu;
    let additive = ((mode >> 8u) & 1u) != 0u;
    if (additive) {
        if (alpha >= 64u) {
            return pack(min(s + d, maxes()));
        }
        return pack(min(((s * alpha) >> vec3<u32>(6u)) + d, maxes()));
    }
    if (alpha >= 64u) {
        return src_c;
    }
    return pack(((s * alpha) >> vec3<u32>(6u)) + ((d * (64u - alpha)) >> vec3<u32>(6u)));
}

@compute @workgroup_size(16, 16, 1)
fn main(@builtin(workgroup_id) wg: vec3<u32>, @builtin(local_invocation_id) lid: vec3<u32>) {
    let slot = wg.x + wg.y * 65535u;
    if (slot >= p.active_count) {
        return;
    }
    let tile = active_tiles[slot];
    let px = (tile % p.tiles_x) * 16u + lid.x;
    let py = (tile / p.tiles_x) * 16u + lid.y;
    if (px >= p.size || py >= p.size) {
        return;
    }
    let index = py * p.size + px;
    var c = fb[index];
    let start = offsets[tile];
    let end = offsets[tile + 1u];
    var touched = false;
    for (var k = start; k < end; k++) {
        let s = shapes[items[k]];
        if (covers(s, i32(px), i32(py))) {
            c = blend(s.color, c, s.mode);
            touched = true;
        }
    }
    if (touched) {
        fb[index] = c;
    }
}
