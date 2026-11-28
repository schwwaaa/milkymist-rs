// HD softening: one pass of a separable blur on the feedback image.
// Integer weights sum to 256; result rounded half to even; edges clamp.
// Mirrors cpu::soften_pass. See plan::soften_kernel for why it exists.

struct Params {
    n: u32,
    radius: u32,
    horizontal: u32,
    _pad: u32,
}

@group(0) @binding(0) var<uniform> p: Params;
@group(0) @binding(1) var<storage, read> weights: array<u32>;
@group(0) @binding(2) var<storage, read> src: array<u32>;
@group(0) @binding(3) var<storage, read_write> dst: array<u32>;


@compute @workgroup_size(8, 8, 1)
fn main(@builtin(global_invocation_id) gid: vec3<u32>) {
    if (gid.x >= p.n || gid.y >= p.n) {
        return;
    }
    let n = i32(p.n);
    let r = i32(p.radius);
    var s = vec3<u32>(0u);
    for (var k = 0; k <= 2 * r; k++) {
        let o = k - r;
        var x = i32(gid.x);
        var y = i32(gid.y);
        if (p.horizontal != 0u) {
            x = clamp(x + o, 0, n - 1);
        } else {
            y = clamp(y + o, 0, n - 1);
        }
        s += unpack(src[u32(y * n + x)]) * weights[k];
    }
    dst[gid.y * p.n + gid.x] = pack(round_half_even(s, 8u));
}
