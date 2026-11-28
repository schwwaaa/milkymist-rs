//! Compiled patch + evaluator.
//!
//! Replaces the PFPU and `eval.c`. Each frame:
//!
//! 1. Built-ins are reset to the patch's initial values; user variables
//!    keep last frame's value (`reinit_all_pfv`).
//! 2. Audio, time and inputs are written in (`set_pfv_from_frd`).
//! 3. The per-frame equations run once.
//! 4. A fixed list of built-ins is copied to per-vertex code
//!    (`transfer_pvv_regs`): warp parameters, audio, time, `q1`–`q8`,
//!    `idmx*`, `osc*`. Per-frame **user** variables do not cross over.
//! 5. For each of the 33×33 mesh points, the per-vertex equations run on a
//!    fresh environment (the FPVM renames registers on assignment, so
//!    nothing carries from one vertex to the next), followed by the built-in
//!    warp (`finish-pvv.fnp`), which produces a texture coordinate in
//!    1/64-texel fixed point.

use crate::builtins::{Pfv, PFV_COUNT};
use crate::lexer::parse_constant;
use crate::math::{as_int, MathMode};
use crate::parser::{BinOp, Expr, Patch, SymId, UnOp};

/// Number of mesh cells per side (`renderer_hmeshlast` / `vmeshlast`).
pub const MESH_CELLS: usize = 32;
/// Number of mesh points per side.
pub const MESH_POINTS: usize = MESH_CELLS + 1;

#[derive(Clone, Copy, Debug)]
enum Op {
    Const(f32),
    Load(u32),
    Un(UnOp),
    Bin(BinOp),
    /// Pops else, then, cond.
    If,
}

#[derive(Clone, Debug)]
struct Stmt {
    target: u32,
    code: Vec<Op>,
}

fn compile_expr(e: &Expr, out: &mut Vec<Op>) {
    match e {
        Expr::Const(c) => out.push(Op::Const(*c)),
        Expr::Var(s) => out.push(Op::Load(*s as u32)),
        Expr::Unary(op, a) => {
            compile_expr(a, out);
            out.push(Op::Un(*op));
        }
        Expr::Binary(op, a, b) => {
            compile_expr(a, out);
            compile_expr(b, out);
            out.push(Op::Bin(*op));
        }
        Expr::If(c, a, b) => {
            compile_expr(c, out);
            compile_expr(a, out);
            compile_expr(b, out);
            out.push(Op::If);
        }
    }
}

fn eval(m: MathMode, code: &[Op], env: &[f32], stack: &mut Vec<f32>) -> f32 {
    stack.clear();
    for op in code {
        match *op {
            Op::Const(c) => stack.push(c),
            Op::Load(s) => stack.push(env[s as usize]),
            Op::Un(u) => {
                let a = stack.pop().expect("stack");
                stack.push(match u {
                    UnOp::Negate => m.negate(a),
                    UnOp::Bnot => m.bnot(a),
                    UnOp::Abs => m.abs(a),
                    UnOp::Sin => m.sin(a),
                    UnOp::Cos => m.cos(a),
                    UnOp::Isin => m.isin(a),
                    UnOp::Icos => m.icos(a),
                    UnOp::F2i => m.f2i(a),
                    UnOp::I2f => m.i2f(a),
                    UnOp::Int => m.int(a),
                    UnOp::Invsqrt => m.invsqrt(a),
                    UnOp::Quake => m.quake(a),
                    UnOp::Sqr => m.sqr(a),
                    UnOp::Sqrt => m.sqrt(a),
                });
            }
            Op::Bin(b) => {
                let y = stack.pop().expect("stack");
                let x = stack.pop().expect("stack");
                stack.push(match b {
                    BinOp::Add => m.add(x, y),
                    BinOp::Sub => m.sub(x, y),
                    BinOp::Mul => m.mul(x, y),
                    BinOp::Div => m.div(x, y),
                    BinOp::Percent => m.percent(x, y),
                    BinOp::Above => m.above(x, y),
                    BinOp::Below => m.below(x, y),
                    BinOp::Equal => m.equal(x, y),
                    BinOp::Max => m.max(x, y),
                    BinOp::Min => m.min(x, y),
                    BinOp::Band => m.band(x, y),
                    BinOp::Bor => m.bor(x, y),
                    BinOp::Tsign => m.tsign(x, y),
                });
            }
            Op::If => {
                let e = stack.pop().expect("stack");
                let t = stack.pop().expect("stack");
                let c = stack.pop().expect("stack");
                stack.push(m.select(c, t, e));
            }
        }
    }
    stack.pop().expect("expression left no value")
}

/// Inputs written into the patch every frame (`set_pfv_from_frd`).
#[derive(Clone, Copy, Debug, Default)]
pub struct FrameInputs {
    pub time: f32,
    pub frame: f32,
    pub bass: f32,
    pub mid: f32,
    pub treb: f32,
    pub bass_att: f32,
    pub mid_att: f32,
    pub treb_att: f32,
    /// DMX inputs, 0..1.
    pub idmx: [f32; 8],
    /// OSC inputs.
    pub osc: [f32; 4],
}

/// Values of every built-in after the per-frame equations ran.
#[derive(Clone, Debug)]
pub struct FrameValues {
    pub values: [f32; PFV_COUNT],
}

impl FrameValues {
    /// Value of a built-in.
    pub fn get(&self, p: Pfv) -> f32 {
        self.values[p.index()]
    }
}

/// The warp mesh: 33×33 texture coordinates in 1/64-texel fixed point,
/// row-major (`points[y * 33 + x]`), as the TMU consumes them.
#[derive(Clone, Debug)]
pub struct Mesh {
    pub points: Vec<[i32; 2]>,
}

impl Default for Mesh {
    fn default() -> Self {
        Mesh {
            points: vec![[0, 0]; MESH_POINTS * MESH_POINTS],
        }
    }
}

/// Constants of the built-in warp, scanned like the original compiler did.
struct WarpConsts {
    half: f32,
    k: [f32; 20],
}

impl WarpConsts {
    fn new() -> Self {
        let c = parse_constant;
        WarpConsts {
            half: c("0.5"),
            k: [
                c("11.68"),
                c("4.0"),
                c("1.413"),
                c("10"), // f0
                c("8.77"),
                c("3.0"),
                c("1.113"),
                c("7"), // f1
                c("10.54"),
                c("1.233"),
                c("3"), // f2 (uses 3.0)
                c("11.49"),
                c("0.933"),
                c("5"), // f3 (uses 4.0)
                c("2"),
                c("1"),
                c("0.0035"),
                c("0.333"),
                c("0.753"),
                c("0.375"),
            ],
        }
    }
}

/// A compiled, runnable patch.
pub struct Program {
    patch: Patch,
    mode: MathMode,
    per_frame: Vec<Stmt>,
    per_vertex: Vec<Stmt>,
    /// Per-frame variable storage; user variables persist across frames.
    env: Vec<f32>,
    /// Built-ins that appear in the patch: (slot, builtin).
    builtin_slots: Vec<(usize, Pfv)>,
    x_slot: Option<usize>,
    y_slot: Option<usize>,
    rad_slot: Option<usize>,
    stack: Vec<f32>,
    /// Values last written by MIDI/OSC controls; visible to per-vertex code
    /// too (`regs_set` in stimuli.c writes both register files).
    controls: Vec<(usize, f32)>,
    /// The patch's own initial values, for [`Program::reset_base`].
    written_initial: [f32; PFV_COUNT],
    c_0825: f32,
    warp: WarpConsts,
}

impl Program {
    /// Compile a parsed patch.
    pub fn new(patch: Patch, mode: MathMode) -> Program {
        let compile = |list: &[crate::parser::Assign]| -> Vec<Stmt> {
            list.iter()
                .map(|a| {
                    let mut code = Vec::new();
                    compile_expr(&a.value, &mut code);
                    Stmt {
                        target: a.target as u32,
                        code,
                    }
                })
                .collect()
        };
        let per_frame = compile(&patch.per_frame);
        let per_vertex = compile(&patch.per_vertex);
        let builtin_slots = patch
            .symbols
            .iter()
            .enumerate()
            .filter_map(|(i, s)| s.builtin.map(|b| (i, b)))
            .collect();
        let env = patch
            .symbols
            .iter()
            .map(|s| s.constant.unwrap_or(0.0))
            .collect();
        let x_slot = patch.symbol("x");
        let y_slot = patch.symbol("y");
        let rad_slot = patch.symbol("rad");
        Program {
            written_initial: patch.initial,
            patch,
            mode,
            per_frame,
            per_vertex,
            env,
            builtin_slots,
            x_slot,
            y_slot,
            rad_slot,
            stack: Vec::with_capacity(64),
            controls: Vec::new(),
            c_0825: parse_constant("0.825"),
            warp: WarpConsts::new(),
        }
    }

    /// The parsed patch this program came from.
    pub fn patch(&self) -> &Patch {
        &self.patch
    }

    /// The arithmetic in use.
    pub fn math_mode(&self) -> MathMode {
        self.mode
    }

    /// Write a per-frame variable directly (used for MIDI/OSC controls,
    /// which write straight into the variable's register on the hardware).
    pub fn set_variable(&mut self, id: SymId, value: f32) {
        if let Some(slot) = self.env.get_mut(id) {
            *slot = value;
        }
    }

    /// Write a control value (MIDI/OSC binding). Like the hardware, the
    /// value lands in the per-frame variable *and* is what per-vertex code
    /// sees for that name, until the next control write.
    pub fn set_control(&mut self, id: SymId, value: f32) {
        self.set_variable(id, value);
        match self.controls.iter_mut().find(|(i, _)| *i == id) {
            Some(c) => c.1 = value,
            None => self.controls.push((id, value)),
        }
    }

    /// Change a built-in's starting value (the value it is reset to at the
    /// start of every frame, before the per-frame equations run).
    pub fn set_base(&mut self, p: Pfv, value: f32) {
        self.patch.initial[p.index()] = value;
    }

    /// A built-in's starting value as written in the patch.
    pub fn written_base(&self, p: Pfv) -> f32 {
        self.written_initial[p.index()]
    }

    /// Restore a built-in's starting value to what the patch says.
    pub fn reset_base(&mut self, p: Pfv) {
        self.patch.initial[p.index()] = self.written_initial[p.index()];
    }

    /// Current value of a per-frame variable.
    pub fn variable(&self, id: SymId) -> f32 {
        self.env.get(id).copied().unwrap_or(0.0)
    }

    /// Run the per-frame equations.
    pub fn eval_frame(&mut self, input: &FrameInputs) -> FrameValues {
        let mut values = self.patch.initial;
        let set = |v: &mut [f32; PFV_COUNT], p: Pfv, x: f32| v[p.index()] = x;
        set(&mut values, Pfv::Time, input.time);
        set(&mut values, Pfv::Frame, input.frame);
        set(&mut values, Pfv::Bass, input.bass);
        set(&mut values, Pfv::Mid, input.mid);
        set(&mut values, Pfv::Treb, input.treb);
        set(&mut values, Pfv::BassAtt, input.bass_att);
        set(&mut values, Pfv::MidAtt, input.mid_att);
        set(&mut values, Pfv::TrebAtt, input.treb_att);
        let idmx = [
            Pfv::Idmx1,
            Pfv::Idmx2,
            Pfv::Idmx3,
            Pfv::Idmx4,
            Pfv::Idmx5,
            Pfv::Idmx6,
            Pfv::Idmx7,
            Pfv::Idmx8,
        ];
        for (p, v) in idmx.iter().zip(input.idmx) {
            set(&mut values, *p, v);
        }
        for (p, v) in [Pfv::Osc1, Pfv::Osc2, Pfv::Osc3, Pfv::Osc4]
            .iter()
            .zip(input.osc)
        {
            set(&mut values, *p, v);
        }

        for &(slot, p) in &self.builtin_slots {
            self.env[slot] = values[p.index()];
        }
        for s in &self.per_frame {
            let v = eval(self.mode, &s.code, &self.env, &mut self.stack);
            self.env[s.target as usize] = v;
        }
        for &(slot, p) in &self.builtin_slots {
            values[p.index()] = self.env[slot];
        }
        FrameValues { values }
    }

    /// Run the per-vertex equations and the built-in warp for every mesh
    /// point. `texsize` is the feedback texture size in texels (512 on the
    /// hardware).
    pub fn eval_mesh(&mut self, frame: &FrameValues, texsize: u32, mesh: &mut Mesh) {
        let m = self.mode;
        let nsym = self.patch.symbols.len();
        let mut template = vec![0.0f32; nsym];
        for (i, s) in self.patch.symbols.iter().enumerate() {
            if let Some(c) = s.constant {
                template[i] = c;
            }
        }
        for &(slot, p) in &self.builtin_slots {
            if p.is_per_vertex() {
                template[slot] = frame.get(p);
            }
        }
        for &(id, v) in &self.controls {
            if self.patch.symbols[id].builtin.is_none() {
                template[id] = v;
            }
        }
        let meshsize: f32 = 1.0 / MESH_CELLS as f32;
        let texsize_f = (texsize << 6) as f32;
        let mut env = template.clone();
        let mut stack = std::mem::take(&mut self.stack);

        for yi in 0..MESH_POINTS {
            for xi in 0..MESH_POINTS {
                env.copy_from_slice(&template);
                // init-pvv.fnp
                let x = m.mul(m.i2f(crate::math::from_int(xi as i32)), meshsize);
                let y = m.mul(m.i2f(crate::math::from_int(yi as i32)), meshsize);
                let h = self.warp.half;
                let rad = m.sqrt(m.add(m.sqr(m.sub(x, h)), m.sqr(m.sub(y, h))));
                if let Some(s) = self.x_slot {
                    env[s] = x;
                }
                if let Some(s) = self.y_slot {
                    env[s] = y;
                }
                if let Some(s) = self.rad_slot {
                    env[s] = rad;
                }

                for s in &self.per_vertex {
                    let v = eval(m, &s.code, &env, &mut stack);
                    env[s.target as usize] = v;
                }

                // Read back the inputs of the built-in warp.
                let read = |p: Pfv| -> f32 {
                    self.builtin_slots
                        .iter()
                        .find(|(_, b)| *b == p)
                        .map(|(slot, _)| env[*slot])
                        .unwrap_or_else(|| frame.get(p))
                };
                let x = self.x_slot.map_or(x, |s| env[s]);
                let y = self.y_slot.map_or(y, |s| env[s]);
                let out = self.finish_pvv(
                    x,
                    y,
                    WarpIn {
                        zoom: read(Pfv::Zoom),
                        sx: read(Pfv::Sx),
                        sy: read(Pfv::Sy),
                        cx: read(Pfv::Cx),
                        cy: read(Pfv::Cy),
                        rot: read(Pfv::Rot),
                        dx: read(Pfv::Dx),
                        dy: read(Pfv::Dy),
                        warp: read(Pfv::Warp),
                        time: read(Pfv::Time),
                        speed: read(Pfv::WarpAnimSpeed),
                        scale: read(Pfv::WarpScale),
                    },
                    texsize_f,
                );
                mesh.points[yi * MESH_POINTS + xi] = out;
            }
        }
        self.stack = stack;
    }

    /// `finish-pvv.fnp`, operation by operation in source order.
    fn finish_pvv(&self, x: f32, y: f32, w: WarpIn, texsize: f32) -> [i32; 2] {
        let m = self.mode;
        let k = &self.warp.k;
        let half = self.warp.half;
        let (c11_68, c4, c1_413, c10, c8_77, c3, c1_113, c7) =
            (k[0], k[1], k[2], k[3], k[4], k[5], k[6], k[7]);
        let (c10_54, c1_233, c3i, c11_49, c0_933, c5) = (k[8], k[9], k[10], k[11], k[12], k[13]);
        let (c2, c1, c0035, c0333, c0753, c0375) = (k[14], k[15], k[16], k[17], k[18], k[19]);

        // Zoom
        let invzoom = m.div(c1, w.zoom);
        let xz = m.add(m.mul(invzoom, m.sub(x, half)), half);
        let yz = m.add(m.mul(invzoom, m.sub(y, half)), half);
        // Scale
        let xs = m.add(m.div(m.sub(xz, w.cx), w.sx), w.cx);
        let ys = m.add(m.div(m.sub(yz, w.cy), w.sy), w.cy);
        // Warp
        let wt = m.mul(w.time, w.speed);
        let iws = m.div(c1, w.scale);
        let f0 = m.add(c11_68, m.mul(c4, m.cos(m.add(m.mul(wt, c1_413), c10))));
        let f1 = m.add(c8_77, m.mul(c3, m.cos(m.add(m.mul(wt, c1_113), c7))));
        let f2 = m.add(c10_54, m.mul(c3, m.cos(m.add(m.mul(wt, c1_233), c3i))));
        let f3 = m.add(c11_49, m.mul(c4, m.cos(m.add(m.mul(wt, c0_933), c5))));
        let ox2 = m.sub(m.mul(c2, x), c1);
        let oy2 = m.sub(m.mul(c2, y), c1);
        let wamp = m.mul(w.warp, c0035);
        let xw = m.add(
            xs,
            m.mul(
                wamp,
                m.add(
                    m.sin(m.add(
                        m.mul(wt, c0333),
                        m.mul(iws, m.sub(m.mul(ox2, f0), m.mul(oy2, f3))),
                    )),
                    m.cos(m.sub(
                        m.mul(wt, c0753),
                        m.mul(iws, m.sub(m.mul(ox2, f1), m.mul(oy2, f2))),
                    )),
                ),
            ),
        );
        let yw = m.add(
            ys,
            m.mul(
                wamp,
                m.add(
                    m.cos(m.sub(
                        m.mul(wt, c0375),
                        m.mul(iws, m.add(m.mul(ox2, f2), m.mul(oy2, f1))),
                    )),
                    m.sin(m.add(
                        m.mul(wt, self.c_0825),
                        m.mul(iws, m.add(m.mul(ox2, f0), m.mul(oy2, f3))),
                    )),
                ),
            ),
        );
        // Rotate
        let cosr = m.cos(w.rot);
        let sinr = m.sin(m.sub(0.0, w.rot));
        let u = m.sub(xw, w.cx);
        let v = m.sub(yw, w.cy);
        let xr = m.add(m.sub(m.mul(u, cosr), m.mul(v, sinr)), w.cx);
        let yr = m.add(m.add(m.mul(u, sinr), m.mul(v, cosr)), w.cy);
        // Translate
        let xd = m.sub(xr, w.dx);
        let yd = m.sub(yr, w.dy);
        // To framebuffer coordinates
        [
            as_int(m.f2i(m.mul(xd, texsize))),
            as_int(m.f2i(m.mul(yd, texsize))),
        ]
    }
}

struct WarpIn {
    zoom: f32,
    sx: f32,
    sy: f32,
    cx: f32,
    cy: f32,
    rot: f32,
    dx: f32,
    dy: f32,
    warp: f32,
    time: f32,
    speed: f32,
    scale: f32,
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::parse;

    #[test]
    fn identity_mesh() {
        for mode in [MathMode::Ieee, MathMode::Pfpu] {
            let mut p = Program::new(parse("").unwrap(), mode);
            let f = p.eval_frame(&FrameInputs::default());
            let mut mesh = Mesh::default();
            p.eval_mesh(&f, 512, &mut mesh);
            // With zoom=1, no warp, no rotation, point (i, j) maps to 16·i texels.
            for j in 0..MESH_POINTS {
                for i in 0..MESH_POINTS {
                    let [x, y] = mesh.points[j * MESH_POINTS + i];
                    let ex = (i * 16 * 64) as i32;
                    let ey = (j * 16 * 64) as i32;
                    assert!(
                        (x - ex).abs() <= 1 && (y - ey).abs() <= 1,
                        "{mode:?} ({i},{j}) -> {x},{y}"
                    );
                }
            }
        }
    }

    #[test]
    fn builtins_reset_user_vars_persist() {
        let src = "per_frame:\n zoom = zoom + 1;\n acc = acc + 1;";
        let patch = parse(src).unwrap();
        let acc = patch.symbol("acc").unwrap();
        let mut p = Program::new(patch, MathMode::Ieee);
        for _ in 0..3 {
            let f = p.eval_frame(&FrameInputs::default());
            assert_eq!(f.get(Pfv::Zoom), 2.0);
        }
        assert_eq!(p.variable(acc), 3.0);
    }

    #[test]
    fn controls_reach_per_vertex() {
        let src = "per_frame:\n knob = knob * 0.5;\nper_vertex:\n dx = knob * 0.25;";
        let patch = parse(src).unwrap();
        let knob = patch.symbol("knob").unwrap();
        let mut p = Program::new(patch, MathMode::Ieee);
        p.set_control(knob, 0.5);
        let f = p.eval_frame(&FrameInputs::default());
        assert_eq!(p.variable(knob), 0.25); // per-frame code halved it
        let mut mesh = Mesh::default();
        p.eval_mesh(&f, 512, &mut mesh);
        // per-vertex sees the control value (0.5), not the halved one
        assert_eq!(mesh.points[0][0], -(0.125f32 * 512.0 * 64.0) as i32);
    }

    #[test]
    fn per_frame_user_vars_do_not_reach_per_vertex() {
        let src = "per_frame:\n foo = 1; q1 = 1;\nper_vertex:\n dx = foo*0.25 + q1*0.125;";
        let mut p = Program::new(parse(src).unwrap(), MathMode::Ieee);
        let f = p.eval_frame(&FrameInputs::default());
        let mut mesh = Mesh::default();
        p.eval_mesh(&f, 512, &mut mesh);
        // dx = 0.125 only (foo is 0 per-vertex) → shift by -0.125*512*64
        assert_eq!(mesh.points[0][0], -(0.125f32 * 512.0 * 64.0) as i32);
    }
}
