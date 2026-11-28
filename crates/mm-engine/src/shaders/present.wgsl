// Draw the engine's RGB565 screen buffer into a window.
//
// Colours are expanded like the Milkymist VGA output (vgafb): the top bits
// are copied into the bottom bits ({r[4:0], r[4:2]}). If the window surface
// is sRGB, the GPU would re-encode our values, so we decode first to keep the
// bytes on the wire identical. With `split > 0`, pixels left of `split` come
// from buffer A and the rest from buffer B (A/B comparison).

struct Params {
    width: u32,
    height: u32,
    split: u32,
    // bit 0: the surface is sRGB; bit 1: screen A is 10/10/10 (deep);
    // bit 2: screen B is deep.
    flags: u32,
}

@group(0) @binding(0) var<uniform> p: Params;
@group(0) @binding(1) var<storage, read> screen_a: array<u32>;
@group(0) @binding(2) var<storage, read> screen_b: array<u32>;

@vertex
fn vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4<f32> {
    // One triangle that covers the whole viewport.
    let x = f32(i32(i & 1u) * 4 - 1);
    let y = f32(i32(i >> 1u) * 4 - 1);
    return vec4<f32>(x, y, 0.0, 1.0);
}

fn expand_deep(c: u32) -> vec3<f32> {
    return vec3<f32>(f32((c >> 20u) & 1023u), f32((c >> 10u) & 1023u), f32(c & 1023u)) / 1023.0;
}

fn expand(c: u32) -> vec3<f32> {
    let r = (c >> 11u) & 31u;
    let g = (c >> 5u) & 63u;
    let b = c & 31u;
    let r8 = (r << 3u) | (r >> 2u);
    let g8 = (g << 2u) | (g >> 4u);
    let b8 = (b << 3u) | (b >> 2u);
    return vec3<f32>(f32(r8), f32(g8), f32(b8)) / 255.0;
}

fn srgb_to_linear(c: vec3<f32>) -> vec3<f32> {
    let lo = c / 12.92;
    let hi = pow((c + 0.055) / 1.055, vec3<f32>(2.4));
    return select(hi, lo, c <= vec3<f32>(0.04045));
}

@fragment
fn fs(@builtin(position) pos: vec4<f32>) -> @location(0) vec4<f32> {
    let x = min(u32(pos.x), p.width - 1u);
    let y = min(u32(pos.y), p.height - 1u);
    let i = y * p.width + x;
    var rgb: vec3<f32>;
    if (p.split > 0u && x >= p.split) {
        rgb = select(expand(screen_b[i]), expand_deep(screen_b[i]), (p.flags & 4u) != 0u);
    } else {
        rgb = select(expand(screen_a[i]), expand_deep(screen_a[i]), (p.flags & 2u) != 0u);
    }
    if ((p.flags & 1u) != 0u) {
        rgb = srgb_to_linear(rgb);
    }
    return vec4<f32>(rgb, 1.0);
}
