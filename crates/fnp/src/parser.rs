//! Parser for `.fnp` patches: tokens → [`Patch`].
//!
//! Follows the Lemon grammar in `flickernoise/src/compiler/parser.y`,
//! including its constant folding (`FOLD_UNARY`/`FOLD_BINARY`) and the
//! semantic checks done while parsing:
//!
//! * **Initial section** (before any `per_frame` marker): a built-in may only
//!   be set to a constant; a user variable may only be set to `0`
//!   (declaration, which also marks the patch as new style).
//! * **Old style**: `per_frame=` / `per_vertex=` (and `per_frame_1=` …) tags
//!   are *sticky*: once seen, every later line belongs to that section.
//! * **New style**: `per_frame:` then `per_vertex:` blocks, `midi` device
//!   blocks, `x = range(control)` bindings.
//! * Mixing the two styles is an error.

use crate::builtins::{default_initials, Pfv, PFV_COUNT};
use crate::lexer::{tokenize, Kw, Tok, Token};
use std::collections::HashMap;

/// Index into [`Patch::symbols`].
pub type SymId = usize;

/// A variable name seen in the patch.
#[derive(Clone, Debug)]
pub struct Symbol {
    pub name: String,
    /// Set if the name is (an alias of) a built-in.
    pub builtin: Option<Pfv>,
    /// Image-file tags are compile-time constants.
    pub constant: Option<f32>,
}

/// One-argument functions and operators.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[allow(missing_docs)]
pub enum UnOp {
    Negate,
    Bnot,
    Abs,
    Sin,
    Cos,
    Isin,
    Icos,
    F2i,
    I2f,
    Int,
    Invsqrt,
    Quake,
    Sqr,
    Sqrt,
}

/// Two-argument functions and operators.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[allow(missing_docs)]
pub enum BinOp {
    Add,
    Sub,
    Mul,
    Div,
    Percent,
    Above,
    Below,
    Equal,
    Max,
    Min,
    Band,
    Bor,
    Tsign,
}

/// Expression tree.
#[derive(Clone, Debug, PartialEq)]
pub enum Expr {
    Const(f32),
    Var(SymId),
    Unary(UnOp, Box<Expr>),
    Binary(BinOp, Box<Expr>, Box<Expr>),
    /// `if(cond, then, else)`; both branches are always evaluated.
    If(Box<Expr>, Box<Expr>, Box<Expr>),
}

/// `target = value` in a per-frame or per-vertex section.
#[derive(Clone, Debug)]
pub struct Assign {
    pub target: SymId,
    pub value: Expr,
    pub line: u32,
}

/// How a MIDI control behaves (`midi_dev_type` in parser.y).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MidiDevType {
    /// `fader(...)` and `pot(...)`
    Range,
    Differential,
    Button,
    Switch,
}

/// A control inside a `midi "Device" { ... }` block.
#[derive(Clone, Debug)]
pub struct MidiControl {
    pub name: SymId,
    pub kind: MidiDevType,
    /// 0 = any channel, else 1–16.
    pub channel: u8,
    pub controller: u8,
}

/// `midi "Device" { ... }`
#[derive(Clone, Debug)]
pub struct MidiDevice {
    pub name: String,
    pub controls: Vec<MidiControl>,
}

/// How a bound variable interprets its control (`midi_fn_type`).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[allow(missing_docs)]
pub enum MidiFnType {
    Range,
    Unbounded,
    Cyclic,
    Button,
    Switch,
}

/// `variable = range(control)` and friends.
#[derive(Clone, Debug)]
pub struct MidiBinding {
    pub variable: SymId,
    pub kind: MidiFnType,
    pub control: SymId,
}

/// An image referenced by `imagefileN` / `imagefiles` (1-based slot).
#[derive(Clone, Debug)]
pub struct ImageRef {
    pub slot: u32,
    pub path: String,
}

/// Syntax style of a patch.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Style {
    Unknown,
    /// MilkDrop-like `per_frame=` lines.
    Old,
    /// `per_frame:` blocks.
    New,
}

/// A parsed patch, ready to be compiled by [`crate::Program::new`].
#[derive(Clone, Debug)]
pub struct Patch {
    pub symbols: Vec<Symbol>,
    /// Initial value of every built-in for this patch.
    pub initial: [f32; PFV_COUNT],
    /// Built-ins the patch sets explicitly in its initial section, in order.
    pub initial_set: Vec<Pfv>,
    pub per_frame: Vec<Assign>,
    pub per_vertex: Vec<Assign>,
    pub midi_devices: Vec<MidiDevice>,
    pub midi_bindings: Vec<MidiBinding>,
    pub images: Vec<ImageRef>,
    pub style: Style,
}

impl Patch {
    /// Find a symbol by exact name.
    pub fn symbol(&self, name: &str) -> Option<SymId> {
        self.symbols.iter().position(|s| s.name == name)
    }
}

/// A parse or semantic error with its 1-based line.
#[derive(Clone, Debug, PartialEq)]
pub struct ParseError {
    pub line: u32,
    pub message: String,
}

impl std::fmt::Display for ParseError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "line {}: {}", self.line, self.message)
    }
}

impl std::error::Error for ParseError {}

#[derive(Clone, Copy, PartialEq)]
enum Section {
    Initial,
    PerFrame,
    PerVertex,
}

struct Parser {
    toks: Vec<Token>,
    pos: usize,
    patch: Patch,
    names: HashMap<String, SymId>,
    section: Section,
    seen_per_vertex_label: bool,
}

type PResult<T> = Result<T, ParseError>;

/// Parse a patch from source text.
pub fn parse(src: &str) -> Result<Patch, ParseError> {
    let toks = tokenize(src).map_err(|e| ParseError {
        line: e.line,
        message: e.message,
    })?;
    let mut p = Parser {
        toks,
        pos: 0,
        patch: Patch {
            symbols: Vec::new(),
            initial: default_initials(),
            initial_set: Vec::new(),
            per_frame: Vec::new(),
            per_vertex: Vec::new(),
            midi_devices: Vec::new(),
            midi_bindings: Vec::new(),
            images: Vec::new(),
            style: Style::Unknown,
        },
        names: HashMap::new(),
        section: Section::Initial,
        seen_per_vertex_label: false,
    };
    p.patch_body()?;
    Ok(p.patch)
}

impl Parser {
    // ----- token helpers -----

    fn peek(&self) -> &Tok {
        &self.toks[self.pos].kind
    }

    fn peek_at(&self, n: usize) -> &Tok {
        let i = (self.pos + n).min(self.toks.len() - 1);
        &self.toks[i].kind
    }

    fn line(&self) -> u32 {
        self.toks[self.pos].line
    }

    fn bump(&mut self) -> Tok {
        let t = self.toks[self.pos].kind.clone();
        if self.pos + 1 < self.toks.len() {
            self.pos += 1;
        }
        t
    }

    fn fail<T>(&self, message: impl Into<String>) -> PResult<T> {
        Err(ParseError {
            line: self.line(),
            message: message.into(),
        })
    }

    fn expect(&mut self, want: Tok, what: &str) -> PResult<()> {
        if *self.peek() == want {
            self.bump();
            Ok(())
        } else {
            self.fail(format!("parse error: expected {what}"))
        }
    }

    fn skip_semis(&mut self) {
        while *self.peek() == Tok::Semi {
            self.bump();
        }
    }

    fn set_style(&mut self, style: Style) -> PResult<()> {
        if self.patch.style != Style::Unknown && self.patch.style != style {
            return self.fail("mixed old- and new-style patch syntax");
        }
        self.patch.style = style;
        Ok(())
    }

    fn intern(&mut self, name: &str) -> SymId {
        if let Some(&id) = self.names.get(name) {
            return id;
        }
        let id = self.patch.symbols.len();
        self.patch.symbols.push(Symbol {
            name: name.to_string(),
            builtin: Pfv::from_name(name),
            constant: None,
        });
        self.names.insert(name.to_string(), id);
        id
    }

    /// Words that may be used as a variable name (`ident` rule in parser.y):
    /// plain identifiers plus function and MIDI keywords, but not `if`.
    fn ident_word(tok: &Tok) -> Option<String> {
        match tok {
            Tok::Ident(s) => Some(s.clone()),
            Tok::Kw(Kw::If) => None,
            Tok::Kw(k) => Some(k.word().to_string()),
            _ => None,
        }
    }

    // ----- top level -----

    fn patch_body(&mut self) -> PResult<()> {
        loop {
            match self.peek().clone() {
                Tok::Eof => return Ok(()),
                Tok::Semi => {
                    // Stray separators are tolerated.
                    self.bump();
                }
                Tok::PerFrame if *self.peek_at(1) == Tok::Colon => {
                    self.set_style(Style::New)?;
                    if self.seen_per_vertex_label || self.section == Section::PerFrame {
                        return self.fail("parse error: unexpected per_frame:");
                    }
                    self.bump();
                    self.bump();
                    self.section = Section::PerFrame;
                }
                Tok::PerVertex if *self.peek_at(1) == Tok::Colon => {
                    self.set_style(Style::New)?;
                    if self.seen_per_vertex_label {
                        return self.fail("parse error: unexpected per_vertex:");
                    }
                    self.bump();
                    self.bump();
                    self.section = Section::PerVertex;
                    self.seen_per_vertex_label = true;
                }
                Tok::PerFrame | Tok::PerFrameUgly => {
                    self.set_style(Style::Old)?;
                    self.bump();
                    self.expect(Tok::Assign, "'=' after per_frame")?;
                    self.section = Section::PerFrame; // sticky
                }
                Tok::PerVertex | Tok::PerVertexUgly => {
                    self.set_style(Style::Old)?;
                    self.bump();
                    self.expect(Tok::Assign, "'=' after per_vertex")?;
                    self.section = Section::PerVertex; // sticky
                }
                Tok::Kw(Kw::Midi) if matches!(self.peek_at(1), Tok::Str(_)) => self.midi_block()?,
                Tok::ImageFile(n) => {
                    self.bump();
                    self.expect(Tok::Assign, "'='")?;
                    match self.bump() {
                        Tok::FileName(path) => self.patch.images.push(ImageRef { slot: n, path }),
                        _ => return self.fail("parse error: expected file name"),
                    }
                }
                Tok::ImageFiles => self.image_list()?,
                _ => self.assignment()?,
            }
        }
    }

    fn midi_block(&mut self) -> PResult<()> {
        self.bump(); // midi
        let name = match self.bump() {
            Tok::Str(s) => s,
            _ => unreachable!(),
        };
        self.expect(Tok::LBrace, "'{'")?;
        let mut device = MidiDevice {
            name,
            controls: Vec::new(),
        };
        while *self.peek() != Tok::RBrace {
            let line = self.line();
            let Some(word) = Self::ident_word(self.peek()) else {
                return self.fail("parse error in midi block");
            };
            self.bump();
            let sym = self.intern(&word);
            self.expect(Tok::Assign, "'='")?;
            let kind = match self.bump() {
                Tok::Kw(Kw::Fader) | Tok::Kw(Kw::Pot) => MidiDevType::Range,
                Tok::Kw(Kw::Differential) => MidiDevType::Differential,
                Tok::Kw(Kw::Button) => MidiDevType::Button,
                Tok::Kw(Kw::Switch) => MidiDevType::Switch,
                _ => {
                    return Err(ParseError {
                        line,
                        message: "unknown MIDI control type".into(),
                    })
                }
            };
            self.expect(Tok::LParen, "'('")?;
            let a = self.expr()?;
            let b = if *self.peek() == Tok::Comma {
                self.bump();
                Some(self.expr()?)
            } else {
                None
            };
            self.expect(Tok::RParen, "')'")?;
            self.skip_semis();
            let (chan, ctrl) = match b {
                Some(ctrl) => (Some(a), ctrl),
                None => (None, a),
            };
            let channel = match chan {
                None => 0,
                Some(Expr::Const(c)) if (1.0..=16.0).contains(&c) => c as u8,
                Some(Expr::Const(_)) => return self.fail("MIDI channel must be within 1-16"),
                Some(_) => return self.fail("MIDI channel must be a constant"),
            };
            let controller = match ctrl {
                Expr::Const(c) if (0.0..128.0).contains(&c) => c as u8,
                Expr::Const(_) => return self.fail("MIDI controller must be within 0-127"),
                _ => return self.fail("MIDI controller must be a constant"),
            };
            device.controls.push(MidiControl {
                name: sym,
                kind,
                channel,
                controller,
            });
        }
        self.bump(); // }
        self.skip_semis();
        self.patch.midi_devices.push(device);
        Ok(())
    }

    fn image_list(&mut self) -> PResult<()> {
        self.bump(); // imagefiles
        self.expect(Tok::Assign, "'='")?;
        let mut slot = 1u32;
        loop {
            let tag = if let Tok::Tag(t) = self.peek().clone() {
                self.bump();
                Some(t)
            } else {
                None
            };
            let path = match self.bump() {
                Tok::FileName(s) | Tok::Str(s) => s,
                _ => return self.fail("parse error: expected file name"),
            };
            if let Some(tag) = tag {
                let id = self.intern(&tag);
                if self.patch.symbols[id].builtin.is_some()
                    || self.patch.symbols[id].constant.is_some()
                {
                    return self.fail(format!("tag \"{tag}\" is already in use"));
                }
                self.patch.symbols[id].constant = Some((slot - 1) as f32);
            }
            self.patch.images.push(ImageRef { slot, path });
            slot += 1;
            if *self.peek() == Tok::Comma {
                self.bump();
            } else {
                break;
            }
        }
        self.skip_semis();
        Ok(())
    }

    fn assignment(&mut self) -> PResult<()> {
        let line = self.line();
        let Some(word) = Self::ident_word(self.peek()) else {
            return self.fail("parse error");
        };
        self.bump();
        let target = self.intern(&word);
        self.expect(Tok::Assign, "'='")?;
        if self.patch.symbols[target].constant.is_some() {
            return self.fail(format!("\"{word}\" is a constant"));
        }

        // MIDI binding: `x = range(control)`.
        let fn_type = match self.peek() {
            Tok::Kw(Kw::Range) => Some(MidiFnType::Range),
            Tok::Kw(Kw::Unbounded) => Some(MidiFnType::Unbounded),
            Tok::Kw(Kw::Cyclic) => Some(MidiFnType::Cyclic),
            Tok::Kw(Kw::Button) => Some(MidiFnType::Button),
            Tok::Kw(Kw::Switch) => Some(MidiFnType::Switch),
            _ => None,
        };
        if let Some(kind) = fn_type {
            if *self.peek_at(1) == Tok::LParen
                && Self::ident_word(self.peek_at(2)).is_some()
                && *self.peek_at(3) == Tok::RParen
            {
                self.bump();
                self.bump();
                let control_name = Self::ident_word(self.peek()).unwrap();
                self.bump();
                self.bump();
                self.skip_semis();
                if self.patch.symbols[target]
                    .builtin
                    .is_some_and(|b| b.is_live())
                {
                    return Err(ParseError {
                        line,
                        message: format!("\"{word}\" cannot be used as control variable"),
                    });
                }
                let control = self.intern(&control_name);
                self.patch.midi_bindings.push(MidiBinding {
                    variable: target,
                    kind,
                    control,
                });
                return Ok(());
            }
        }

        let mut value = self.expr()?;
        let cond = if *self.peek() == Tok::Kw(Kw::If) {
            self.bump();
            Some(self.expr()?)
        } else {
            None
        };
        self.skip_semis();

        let builtin = self.patch.symbols[target].builtin;
        if self.section == Section::Initial {
            match builtin {
                None => {
                    // Declaring a user variable.
                    if value != Expr::Const(0.0) {
                        return Err(ParseError {
                            line,
                            message: "can initialize non-system variables only to zero".into(),
                        });
                    }
                    if cond.is_some() {
                        return Err(ParseError {
                            line,
                            message: "initialization cannot be conditional".into(),
                        });
                    }
                    self.set_style(Style::New)?;
                }
                Some(pfv) => {
                    if let Some(c) = cond {
                        value = conditional(c, value, Expr::Var(target));
                    }
                    let v = match value {
                        Expr::Const(v) => v,
                        _ => {
                            return Err(ParseError {
                                line,
                                message: "value must be a constant".into(),
                            })
                        }
                    };
                    self.patch.initial[pfv.index()] = v;
                    if !self.patch.initial_set.contains(&pfv) {
                        self.patch.initial_set.push(pfv);
                    }
                }
            }
            return Ok(());
        }

        if let Some(c) = cond {
            value = conditional(c, value, Expr::Var(target));
        }
        let a = Assign {
            target,
            value,
            line,
        };
        match self.section {
            Section::PerFrame => self.patch.per_frame.push(a),
            Section::PerVertex => self.patch.per_vertex.push(a),
            Section::Initial => unreachable!(),
        }
        Ok(())
    }

    // ----- expressions (precedence climbing, lowest first) -----

    fn expr(&mut self) -> PResult<Expr> {
        let a = self.or_expr()?;
        if *self.peek() == Tok::Question {
            self.bump();
            let b = self.expr()?;
            self.expect(Tok::Colon, "':'")?;
            let c = self.expr()?;
            return Ok(conditional(a, b, c));
        }
        Ok(a)
    }

    fn or_expr(&mut self) -> PResult<Expr> {
        let mut a = self.and_expr()?;
        while *self.peek() == Tok::OrOr {
            self.bump();
            let b = self.and_expr()?;
            a = fold_binary(BinOp::Bor, a, b);
        }
        Ok(a)
    }

    fn and_expr(&mut self) -> PResult<Expr> {
        let mut a = self.equal_expr()?;
        while *self.peek() == Tok::AndAnd {
            self.bump();
            let b = self.equal_expr()?;
            a = fold_binary(BinOp::Band, a, b);
        }
        Ok(a)
    }

    fn equal_expr(&mut self) -> PResult<Expr> {
        let mut a = self.rel_expr()?;
        loop {
            match self.peek() {
                Tok::Eq => {
                    self.bump();
                    let b = self.rel_expr()?;
                    a = fold_binary(BinOp::Equal, a, b);
                }
                Tok::Ne => {
                    self.bump();
                    let b = self.rel_expr()?;
                    a = fold_unary(UnOp::Bnot, fold_binary(BinOp::Equal, a, b));
                }
                _ => return Ok(a),
            }
        }
    }

    fn rel_expr(&mut self) -> PResult<Expr> {
        let mut a = self.add_expr()?;
        loop {
            let op = self.peek().clone();
            if !matches!(op, Tok::Lt | Tok::Gt | Tok::Le | Tok::Ge) {
                return Ok(a);
            }
            self.bump();
            let b = self.add_expr()?;
            a = match op {
                Tok::Lt => fold_binary(BinOp::Below, a, b),
                Tok::Gt => fold_binary(BinOp::Above, a, b),
                Tok::Le => fold_unary(UnOp::Bnot, fold_binary(BinOp::Above, a, b)),
                _ => fold_unary(UnOp::Bnot, fold_binary(BinOp::Below, a, b)),
            };
        }
    }

    fn add_expr(&mut self) -> PResult<Expr> {
        let mut a = self.mul_expr()?;
        loop {
            let op = match self.peek() {
                Tok::Plus => BinOp::Add,
                Tok::Minus => BinOp::Sub,
                _ => return Ok(a),
            };
            self.bump();
            let b = self.mul_expr()?;
            a = fold_binary(op, a, b);
        }
    }

    fn mul_expr(&mut self) -> PResult<Expr> {
        let mut a = self.unary_expr()?;
        loop {
            let op = match self.peek() {
                Tok::Star => BinOp::Mul,
                Tok::Slash => BinOp::Div,
                Tok::Percent => BinOp::Percent,
                _ => return Ok(a),
            };
            self.bump();
            let b = self.unary_expr()?;
            a = fold_binary(op, a, b);
        }
    }

    fn unary_expr(&mut self) -> PResult<Expr> {
        match self.peek() {
            Tok::Minus => {
                self.bump();
                let a = self.unary_expr()?;
                Ok(fold_unary(UnOp::Negate, a))
            }
            Tok::Not => {
                self.bump();
                let a = self.unary_expr()?;
                Ok(fold_unary(UnOp::Bnot, a))
            }
            _ => self.primary_expr(),
        }
    }

    fn call_args(&mut self, n: usize) -> PResult<Vec<Expr>> {
        self.expect(Tok::LParen, "'('")?;
        let mut args = Vec::with_capacity(n);
        for i in 0..n {
            if i > 0 {
                self.expect(Tok::Comma, "','")?;
            }
            args.push(self.expr()?);
        }
        self.expect(Tok::RParen, "')'")?;
        Ok(args)
    }

    fn primary_expr(&mut self) -> PResult<Expr> {
        let tok = self.peek().clone();
        let called = *self.peek_at(1) == Tok::LParen;
        if let Tok::Kw(kw) = tok {
            if called || kw == Kw::If {
                self.bump();
                let unary = |op| -> Option<UnOp> { Some(op) };
                let un = match kw {
                    Kw::Abs => unary(UnOp::Abs),
                    Kw::Cos => unary(UnOp::Cos),
                    Kw::F2i => unary(UnOp::F2i),
                    Kw::Icos => unary(UnOp::Icos),
                    Kw::I2f => unary(UnOp::I2f),
                    Kw::Int => unary(UnOp::Int),
                    Kw::Invsqrt => unary(UnOp::Invsqrt),
                    Kw::Isin => unary(UnOp::Isin),
                    Kw::Quake => unary(UnOp::Quake),
                    Kw::Sin => unary(UnOp::Sin),
                    Kw::Sqr => unary(UnOp::Sqr),
                    Kw::Sqrt => unary(UnOp::Sqrt),
                    Kw::Bnot => unary(UnOp::Bnot),
                    _ => None,
                };
                if let Some(op) = un {
                    let mut a = self.call_args(1)?;
                    let a = a.pop().unwrap();
                    // Only sqr, sqrt and bnot fold; the "misc" functions don't.
                    return Ok(match op {
                        UnOp::Sqr | UnOp::Sqrt | UnOp::Bnot => fold_unary(op, a),
                        _ => Expr::Unary(op, Box::new(a)),
                    });
                }
                let bin = match kw {
                    Kw::Above => Some(BinOp::Above),
                    Kw::Below => Some(BinOp::Below),
                    Kw::Equal => Some(BinOp::Equal),
                    Kw::Max => Some(BinOp::Max),
                    Kw::Min => Some(BinOp::Min),
                    Kw::Band => Some(BinOp::Band),
                    Kw::Bor => Some(BinOp::Bor),
                    Kw::Tsign => Some(BinOp::Tsign),
                    _ => None,
                };
                if let Some(op) = bin {
                    let mut args = self.call_args(2)?;
                    let b = args.pop().unwrap();
                    let a = args.pop().unwrap();
                    return Ok(if op == BinOp::Tsign {
                        Expr::Binary(op, Box::new(a), Box::new(b))
                    } else {
                        fold_binary(op, a, b)
                    });
                }
                if kw == Kw::If {
                    let mut args = self.call_args(3)?;
                    let c = args.pop().unwrap();
                    let b = args.pop().unwrap();
                    let a = args.pop().unwrap();
                    return Ok(conditional(a, b, c));
                }
                // MIDI keywords followed by '(' are not expressions.
                return self.fail(format!("parse error near '{}'", kw.word()));
            }
        }
        match tok {
            Tok::LParen => {
                self.bump();
                let e = self.expr()?;
                self.expect(Tok::RParen, "')'")?;
                Ok(e)
            }
            Tok::Constant(c) => {
                self.bump();
                Ok(Expr::Const(c))
            }
            _ => {
                let Some(word) = Self::ident_word(&tok) else {
                    return self.fail("parse error");
                };
                self.bump();
                let id = self.intern(&word);
                Ok(match self.patch.symbols[id].constant {
                    Some(c) => Expr::Const(c),
                    None => Expr::Var(id),
                })
            }
        }
    }
}

fn b2f(b: bool) -> f32 {
    if b {
        1.0
    } else {
        0.0
    }
}

/// `FOLD_UNARY` from parser.y (host `float` arithmetic).
fn fold_unary(op: UnOp, a: Expr) -> Expr {
    if let Expr::Const(a) = a {
        let v = match op {
            UnOp::Negate => -a,
            UnOp::Bnot => b2f(a == 0.0),
            UnOp::Sqr => a * a,
            UnOp::Sqrt => a.sqrt(),
            _ => return Expr::Unary(op, Box::new(Expr::Const(a))),
        };
        return Expr::Const(v);
    }
    Expr::Unary(op, Box::new(a))
}

/// `FOLD_BINARY` from parser.y.
fn fold_binary(op: BinOp, a: Expr, b: Expr) -> Expr {
    if let (Expr::Const(x), Expr::Const(y)) = (&a, &b) {
        let (x, y) = (*x, *y);
        let v = match op {
            BinOp::Add => x + y,
            BinOp::Sub => x - y,
            BinOp::Mul => x * y,
            BinOp::Div => x / y,
            BinOp::Percent => x - y * ((x / y) as i32 as f32),
            BinOp::Above => b2f(x > y),
            BinOp::Below => b2f(x < y),
            BinOp::Equal => b2f(x == y),
            BinOp::Max => {
                if x > y {
                    x
                } else {
                    y
                }
            }
            BinOp::Min => {
                if x < y {
                    x
                } else {
                    y
                }
            }
            BinOp::Band => b2f(x != 0.0 && y != 0.0),
            BinOp::Bor => b2f(x != 0.0 || y != 0.0),
            BinOp::Tsign => return Expr::Binary(op, Box::new(a), Box::new(b)),
        };
        return Expr::Const(v);
    }
    Expr::Binary(op, Box::new(a), Box::new(b))
}

/// `conditional()` from parser.y: strip `bnot` by swapping branches, and
/// pick a branch outright when the condition is constant.
fn conditional(mut a: Expr, mut b: Expr, mut c: Expr) -> Expr {
    while let Expr::Unary(UnOp::Bnot, inner) = a {
        a = *inner;
        std::mem::swap(&mut b, &mut c);
    }
    match a {
        Expr::Const(v) if v != 0.0 => b,
        Expr::Const(_) => c,
        _ => Expr::If(Box::new(a), Box::new(b), Box::new(c)),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn old_style_sections_are_sticky() {
        let p = parse("zoom=1.5\nper_frame=\nrot = 1;\nq1 = 2;\nper_vertex=dx = x").unwrap();
        assert_eq!(p.style, Style::Old);
        assert_eq!(p.initial[Pfv::Zoom.index()], 1.5);
        assert_eq!(p.per_frame.len(), 2);
        assert_eq!(p.per_vertex.len(), 1);
    }

    #[test]
    fn new_style_with_midi() {
        let src = "midi \"Gizmo\" { main = fader(102); b = button(2, 16); }\n\
                   s = range(main);\nper_frame:\n wave_scale = s*10;\n s = s*0.99;";
        let p = parse(src).unwrap();
        assert_eq!(p.style, Style::New);
        assert_eq!(p.midi_devices[0].controls.len(), 2);
        assert_eq!(p.midi_devices[0].controls[1].channel, 2);
        assert_eq!(p.midi_bindings.len(), 1);
        assert_eq!(p.per_frame.len(), 2);
    }

    #[test]
    fn mixing_styles_fails() {
        assert!(parse("per_frame:\nzoom=1\nper_frame=rot=1").is_err());
    }

    #[test]
    fn user_vars_init_only_to_zero() {
        assert!(parse("foo = 0;").is_ok());
        assert!(parse("foo = 1;").is_err());
        assert!(parse("zoom = time;").is_err());
    }

    #[test]
    fn folding_and_conditionals() {
        let p = parse("per_frame=a = 2*3 - -1;\nb = 1 if 0;\nc = !x ? 4 : 5").unwrap();
        assert_eq!(p.per_frame[0].value, Expr::Const(7.0));
        // `b = 1 if 0` → keeps b
        assert!(matches!(p.per_frame[1].value, Expr::Var(_)));
        // `!x ? 4 : 5` → if(x, 5, 4)
        assert!(matches!(&p.per_frame[2].value, Expr::If(_, b, c)
            if **b == Expr::Const(5.0) && **c == Expr::Const(4.0)));
    }

    #[test]
    fn function_names_as_variables() {
        let p = parse("per_frame=sin = 1; min = sin + 1;").unwrap();
        assert_eq!(p.per_frame.len(), 2);
    }
}
