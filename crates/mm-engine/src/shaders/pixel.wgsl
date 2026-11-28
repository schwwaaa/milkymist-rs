// Pixel format, shared by every compute shader (prepended by gpu.rs).
//
// DEEP = false: RGB565, the Milkymist's format; all arithmetic bit-exact.
// DEEP = true:  10/10/10 bits per channel, for the smooth high-frame-rate
//               mode (see pixel::Depth in the Rust code, which mirrors this).
override DEEP: bool = false;

fn bits() -> vec3<u32> {
    return select(vec3<u32>(5u, 6u, 5u), vec3<u32>(10u, 10u, 10u), DEEP);
}

fn maxes() -> vec3<u32> {
    return (vec3<u32>(1u) << bits()) - vec3<u32>(1u);
}

fn unpack(c: u32) -> vec3<u32> {
    let b = bits();
    let m = maxes();
    return vec3<u32>((c >> (b.y + b.z)) & m.x, (c >> b.z) & m.y, c & m.z);
}

fn pack(v: vec3<u32>) -> u32 {
    let b = bits();
    let m = maxes();
    return ((v.x & m.x) << (b.y + b.z)) | ((v.y & m.y) << b.z) | (v.z & m.z);
}

// Divide by 2^shift, round half to even (tmu2_blend.v, tmu2_alpha.v).
fn round_half_even(s: vec3<u32>, shift: u32) -> vec3<u32> {
    let q = s >> vec3<u32>(shift);
    let half = (s >> vec3<u32>(shift - 1u)) & vec3<u32>(1u);
    let rest = s & vec3<u32>((1u << (shift - 1u)) - 1u);
    let nonzero = select(vec3<u32>(0u), vec3<u32>(1u), rest != vec3<u32>(0u));
    return q + (half & (nonzero | (q & vec3<u32>(1u))));
}

// Per-pixel, per-frame random bits for unbiased rounding (pixel::dither_hash).
fn dither_hash(index: u32, seed: u32) -> u32 {
    var h = (index * 0x9E3779B1u) ^ (seed * 0x85EBCA6Bu);
    h ^= h >> 16u;
    h *= 0x7FEB352Du;
    h ^= h >> 15u;
    h *= 0x846CA68Bu;
    h ^= h >> 16u;
    return h;
}
