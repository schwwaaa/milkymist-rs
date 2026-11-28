// Milkymist TMU on the GPU: one thread per destination pixel.
//
// Mirrors src/tmu.rs (the CPU reference) and src/pixel.rs step by step.
// Images are arrays of u32, one pixel each (format: pixel.wgsl).
// See tmu.rs for the hardware files each step comes from.

struct Params {
    hcells: u32,
    vcells: u32,
    mesh_stride: u32,
    tex_w: u32,
    tex_h: u32,
    wrap: u32,
    dst_w: u32,
    dst_h: u32,
    dst_x: i32,
    dst_y: i32,
    square_w: u32,
    square_h: u32,
    brightness: u32,
    alpha: u32,
    additive: u32,
    coord_bits: u32,
    // Chroma key in the pixel format (tmu2_decay.v), used if chroma_on != 0.
    chroma: u32,
    chroma_on: u32,
    // Varies every frame: random rounding of the deep-format decay.
    seed: u32,
    // Deep: the hardware's rounding-down fade (pixel::hw_floor_loss).
    floor_b: u32,
    floor_p: u32,
    floor_k: u32,
    _pad0: u32,
    _pad1: u32,
}

@group(0) @binding(0) var<uniform> p: Params;
@group(0) @binding(1) var<storage, read> vertices: array<vec2<i32>>;
@group(0) @binding(2) var<storage, read> src: array<u32>;
@group(0) @binding(3) var<storage, read_write> dst: array<u32>;

// Closed form of the hardware's stepping interpolator (see tmu::dda).
fn dda(delta: i32, n: u32, div: u32) -> i32 {
    let mag = u32(abs(delta));
    let q = mag / div;
    let r = mag % div;
    let corrections = (n * r + div - 1u - div / 2u) / div;
    let v = i32(n * q + corrections);
    return select(-v, v, delta >= 0);
}

fn sext(v: i32) -> i32 {
    let s = 32u - p.coord_bits;
    return (v << s) >> s;
}

fn clamp_coord(t: u32, size: u32, sign_bit: u32) -> u32 {
    let max = (size - 1u) << 6u;
    if ((t & sign_bit) != 0u) {
        return 0u;
    }
    if ((t & (sign_bit - 1u)) > max) {
        return max;
    }
    return t;
}

fn fetch(i: u32) -> u32 {
    if (i < p.tex_w * p.tex_h) {
        return src[i];
    }
    return 0u;
}


fn bilinear(a: u32, b: u32, c: u32, d: u32, fx: u32, fy: u32) -> u32 {
    let ix = 64u - fx;
    let iy = 64u - fy;
    let s = unpack(a) * (ix * iy) + unpack(b) * (fx * iy) + unpack(c) * (ix * fy) + unpack(d) * (fx * fy);
    return pack(round_half_even(s, 12u));
}

// RGB565: (brightness+1)·c >> 6, always rounding down (the hardware).
// Deep: (brightness+1)·c >> 10, rounded up or down at random in proportion
// to the remainder, so the average is exact (pixel::decay_d).
// Same as pixel::hw_floor_loss (u64 arithmetic split to stay in u32).
fn floor_at(n: u32, b: u32, f: u32) -> u32 {
    return ((n * b) & 63u) * (1023u - f) + (((n + 1u) * b) & 63u) * f;
}

fn hw_floor_loss(v: u32, m: u32) -> u32 {
    if (p.floor_k == 0u || (p.floor_b >= 64u && p.floor_p == 0u)) {
        return 0u;
    }
    let x = v * m;
    let n = x / 1023u;
    let f = x % 1023u;
    let b1 = min(p.floor_b + 1u, 64u);
    let a0 = floor_at(n, p.floor_b, f); // < 2^16
    let a1 = floor_at(n, b1, f);
    // l = a0·(1024−p) + a1·p  (< 2^26); loss = l·k / (64·m·1024).
    let l = a0 * (1024u - p.floor_p) + a1 * p.floor_p;
    // l·k can reach 2^36: split l = hi·2^10 + lo.
    let hi = l >> 10u;
    let lo = l & 1023u;
    let num_hi = hi * p.floor_k; // < 2^26
    let num_lo = lo * p.floor_k; // < 2^20
    // ⌊(hi·2^10·k + lo·k) / (2^16·m)⌋ = ⌊(hi·k + ⌊lo·k / 2^10⌋) / (2^6·m)⌋
    // exactly (nested floors), so this equals the CPU's u64 result.
    return (num_hi + (num_lo >> 10u)) / (64u * m);
}

fn decay(c: u32, brightness: u32, index: u32) -> u32 {
    if (DEEP) {
        let h = dither_hash(index, p.seed);
        let r = vec3<u32>(h & 1023u, (h >> 10u) & 1023u, (h >> 20u) & 1023u);
        let t = unpack(c) * (brightness + 1u);
        let v = unpack(c);
        let loss = vec3<u32>(hw_floor_loss(v.x, 31u), hw_floor_loss(v.y, 63u), hw_floor_loss(v.z, 31u));
        return pack((t - min(t, loss) + r) >> vec3<u32>(10u));
    }
    return pack((unpack(c) * (brightness + 1u)) >> vec3<u32>(6u));
}

fn tmu_alpha(src_c: u32, dst_c: u32, alpha: u32, additive: bool) -> u32 {
    let dk = select(63u - alpha, 64u, additive);
    let v = round_half_even(unpack(src_c) * (alpha + 1u) + unpack(dst_c) * dk, 6u);
    return pack(min(v, maxes()));
}

@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gid: vec3<u32>) {
    let gx = gid.x;
    let gy = gid.y;
    if (gx >= p.hcells * p.square_w || gy >= p.vcells * p.square_h) {
        return;
    }
    let px = p.dst_x + i32(gx);
    let py = p.dst_y + i32(gy);
    if (px < 0 || py < 0 || px >= i32(p.dst_w) || py >= i32(p.dst_h)) {
        return;
    }
    let cx = gx / p.square_w;
    let cy = gy / p.square_h;
    let k = gx % p.square_w;
    let l = gy % p.square_h;

    let va = vertices[cy * p.mesh_stride + cx];
    let vb = vertices[cy * p.mesh_stride + cx + 1u];
    let vc = vertices[(cy + 1u) * p.mesh_stride + cx];
    let vd = vertices[(cy + 1u) * p.mesh_stride + cx + 1u];

    let full = (1u << p.coord_bits) - 1u;
    let sign_bit = 1u << (p.coord_bits - 1u);

    var t: array<u32, 2>;
    for (var axis = 0u; axis < 2u; axis++) {
        let ea = sext(va[axis]);
        let eb = sext(vb[axis]);
        let ec = sext(vc[axis]);
        let ed = sext(vd[axis]);
        let left = ea + dda(ec - ea, l, p.square_h);
        let right = eb + dda(ed - eb, l, p.square_h);
        let along = left + dda(right - left, k, p.square_w);
        t[axis] = bitcast<u32>(along) & full;
    }
    var hmask = full;
    var vmask = full;
    if (p.wrap != 0u) {
        hmask = p.tex_w * 64u - 1u;
        vmask = p.tex_h * 64u - 1u;
    }
    let tx = clamp_coord(t[0] & hmask, p.tex_w, sign_bit);
    let ty = clamp_coord(t[1] & vmask, p.tex_h, sign_bit);
    let base = (ty >> 6u) * p.tex_w + (tx >> 6u);
    let texel = bilinear(fetch(base), fetch(base + 1u), fetch(base + p.tex_w), fetch(base + p.tex_w + 1u),
                         tx & 63u, ty & 63u);
    if (p.chroma_on != 0u && texel == p.chroma) {
        return;
    }
    let di = u32(py) * p.dst_w + u32(px);
    let color = decay(texel, p.brightness, di);
    dst[di] = tmu_alpha(color, dst[di], p.alpha, p.additive != 0u);
}
