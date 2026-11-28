//! Tokenizer for `.fnp` patches.
//!
//! A hand-written equivalent of `flickernoise/src/compiler/scanner.re`.
//! Notable behaviours copied from it:
//! * Keywords win only on an exact match; a longer identifier such as
//!   `sinx` is an identifier (re2c longest-match rule).
//! * `per_frame_1`, `per_vertex_3`, `per_pixel_7` are the "ugly" old-style
//!   section tags; `per_pixel` is an alias of `per_vertex`.
//! * Numbers are digits with an optional `.`, accumulated in `f32` digit by
//!   digit exactly like `get_constant()`, so constants round the same way.
//! * `[preset00]` (MilkDrop file header) is skipped.
//! * After `imagefileN =` / `imagefiles =`, file names are scanned with
//!   their own rules (they may contain spaces and dots).

/// A token with the line it starts on (1-based).
#[derive(Clone, Debug, PartialEq)]
pub struct Token {
    pub kind: Tok,
    pub line: u32,
}

/// Token kinds.
#[derive(Clone, Debug, PartialEq)]
pub enum Tok {
    Ident(String),
    Constant(f32),
    Str(String),
    FileName(String),
    /// `name:` prefix inside an `imagefiles` list.
    Tag(String),
    /// A keyword. Function names and MIDI words can still be used as
    /// identifiers by the parser when not followed by `(`.
    Kw(Kw),
    /// `imagefileN`
    ImageFile(u32),
    ImageFiles,
    PerFrame,
    PerVertex,
    /// `per_frame_*`
    PerFrameUgly,
    /// `per_vertex_*`, `per_pixel*`
    PerVertexUgly,
    Plus,
    Minus,
    Star,
    Slash,
    Percent,
    LParen,
    RParen,
    LBrace,
    RBrace,
    Question,
    Colon,
    Not,
    Eq,
    Ne,
    Lt,
    Gt,
    Le,
    Ge,
    AndAnd,
    OrOr,
    Comma,
    Assign,
    Semi,
    Eof,
}

/// Reserved words that are not section markers.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[allow(missing_docs)]
pub enum Kw {
    Above,
    Abs,
    Band,
    Below,
    Bnot,
    Bor,
    Cos,
    Equal,
    F2i,
    Icos,
    I2f,
    If,
    Int,
    Invsqrt,
    Isin,
    Max,
    Min,
    Quake,
    Sin,
    Sqr,
    Sqrt,
    Tsign,
    Midi,
    Fader,
    Pot,
    Differential,
    Button,
    Switch,
    Range,
    Cyclic,
    Unbounded,
}

impl Kw {
    fn from_word(w: &str) -> Option<Kw> {
        use Kw::*;
        Some(match w {
            "above" => Above,
            "abs" => Abs,
            "band" => Band,
            "below" => Below,
            "bnot" => Bnot,
            "bor" => Bor,
            "cos" => Cos,
            "equal" => Equal,
            "f2i" => F2i,
            "icos" => Icos,
            "i2f" => I2f,
            "if" => If,
            "int" => Int,
            "invsqrt" => Invsqrt,
            "isin" => Isin,
            "max" => Max,
            "min" => Min,
            "quake" => Quake,
            "sin" => Sin,
            "sqr" => Sqr,
            "sqrt" => Sqrt,
            "tsign" => Tsign,
            "midi" => Midi,
            "fader" => Fader,
            "pot" => Pot,
            "differential" => Differential,
            "button" => Button,
            "switch" => Switch,
            "range" => Range,
            "cyclic" => Cyclic,
            "unbounded" => Unbounded,
            _ => return None,
        })
    }

    /// The source spelling, used when a keyword is reused as a variable name.
    pub fn word(self) -> &'static str {
        use Kw::*;
        match self {
            Above => "above",
            Abs => "abs",
            Band => "band",
            Below => "below",
            Bnot => "bnot",
            Bor => "bor",
            Cos => "cos",
            Equal => "equal",
            F2i => "f2i",
            Icos => "icos",
            I2f => "i2f",
            If => "if",
            Int => "int",
            Invsqrt => "invsqrt",
            Isin => "isin",
            Max => "max",
            Min => "min",
            Quake => "quake",
            Sin => "sin",
            Sqr => "sqr",
            Sqrt => "sqrt",
            Tsign => "tsign",
            Midi => "midi",
            Fader => "fader",
            Pot => "pot",
            Differential => "differential",
            Button => "button",
            Switch => "switch",
            Range => "range",
            Cyclic => "cyclic",
            Unbounded => "unbounded",
        }
    }
}

/// A lexing error.
#[derive(Clone, Debug, PartialEq)]
pub struct LexError {
    pub line: u32,
    pub message: String,
}

/// Which scanning rules are active (mirrors the re2c conditions).
#[derive(Clone, Copy, PartialEq)]
enum Mode {
    Normal,
    /// After `imagefileN`, waiting for `=`.
    FileName1,
    /// After `imagefileN =`, next item is one file name to end of line.
    FileName2,
    /// After `imagefiles`, waiting for `=`.
    FileNames1,
    /// Inside an `imagefiles` list, expecting a name.
    FileNames2,
    /// Inside an `imagefiles` list after a name: a `,` continues the list.
    FileNamesComma,
}

/// Tokenize a whole patch.
pub fn tokenize(src: &str) -> Result<Vec<Token>, LexError> {
    let b = src.as_bytes();
    let mut i = 0usize;
    let mut line = 1u32;
    let mut out = Vec::new();
    let mut mode = Mode::Normal;

    let err = |line, message: String| Err(LexError { line, message });

    while i < b.len() {
        let c = b[i];
        // Whitespace. In a file-name list a newline ends the list.
        if c == b' ' || c == b'\t' || c == b'\r' || c == b'\n' {
            if c == b'\n' {
                line += 1;
                if mode == Mode::FileNamesComma {
                    mode = Mode::Normal;
                }
            }
            i += 1;
            continue;
        }
        // Comments (allowed in normal mode and inside file-name lists).
        if matches!(mode, Mode::Normal | Mode::FileNames2 | Mode::FileNamesComma)
            && c == b'/'
            && i + 1 < b.len()
        {
            if b[i + 1] == b'/' {
                while i < b.len() && b[i] != b'\n' {
                    i += 1;
                }
                continue;
            }
            if b[i + 1] == b'*' {
                let start_line = line;
                i += 2;
                loop {
                    if i + 1 >= b.len() {
                        return err(start_line, "unterminated comment".into());
                    }
                    if b[i] == b'*' && b[i + 1] == b'/' {
                        i += 2;
                        break;
                    }
                    if b[i] == b'\n' {
                        line += 1;
                    }
                    i += 1;
                }
                continue;
            }
        }

        let start = i;
        let tok_line = line;
        let mut push = |kind: Tok| {
            out.push(Token {
                kind,
                line: tok_line,
            })
        };

        match mode {
            Mode::FileName1 | Mode::FileNames1 => {
                if c == b'=' {
                    mode = if mode == Mode::FileName1 {
                        Mode::FileName2
                    } else {
                        Mode::FileNames2
                    };
                    push(Tok::Assign);
                    i += 1;
                    continue;
                }
                return err(line, "expected '=' after imagefile".into());
            }
            Mode::FileName2 => {
                // One name: up to end of line, trailing blanks trimmed.
                let mut end = i;
                while end < b.len() && !matches!(b[end], b'\n' | b'\r' | 0) {
                    end += 1;
                }
                let name = src[i..end].trim_end_matches([' ', '\t']).to_string();
                i = end;
                mode = Mode::Normal;
                push(Tok::FileName(name));
                continue;
            }
            Mode::FileNames2 => {
                if c == b'"' {
                    let (s, next) = scan_string(src, i).ok_or(LexError {
                        line,
                        message: "unterminated string".into(),
                    })?;
                    i = next;
                    mode = Mode::FileNamesComma;
                    push(Tok::Str(s));
                    continue;
                }
                // Optional `tag:`
                if c.is_ascii_alphabetic() || c == b'_' {
                    let mut j = i;
                    while j < b.len() && (b[j].is_ascii_alphanumeric() || b[j] == b'_') {
                        j += 1;
                    }
                    if j < b.len() && b[j] == b':' {
                        push(Tok::Tag(src[i..j].to_string()));
                        i = j + 1;
                        continue;
                    }
                }
                // A bare name runs to the next `,` `;` `"` or end of line.
                let mut end = i;
                while end < b.len() && !matches!(b[end], b',' | b';' | b'"' | b'\n' | b'\r') {
                    end += 1;
                }
                let name = src[i..end].trim_end_matches([' ', '\t']).to_string();
                i = end;
                mode = Mode::FileNamesComma;
                push(Tok::FileName(name));
                continue;
            }
            Mode::FileNamesComma => {
                if c == b',' {
                    mode = Mode::FileNames2;
                    push(Tok::Comma);
                    i += 1;
                    continue;
                }
                mode = Mode::Normal;
                // fall through to normal scanning of this character
            }
            Mode::Normal => {}
        }

        // ----- normal mode -----
        if src[i..].starts_with("[preset00]") {
            i += "[preset00]".len();
            continue;
        }
        if c.is_ascii_digit() || (c == b'.' && i + 1 < b.len() && b[i + 1].is_ascii_digit()) {
            let mut v: f32 = 0.0;
            while i < b.len() && b[i].is_ascii_digit() {
                v = v * 10.0 + (b[i] - b'0') as f32;
                i += 1;
            }
            if i < b.len() && b[i] == b'.' {
                i += 1;
                let mut m: f32 = 1.0;
                while i < b.len() && b[i].is_ascii_digit() {
                    m /= 10.0;
                    v += m * (b[i] - b'0') as f32;
                    i += 1;
                }
            }
            push(Tok::Constant(v));
            continue;
        }
        if c.is_ascii_alphabetic() || c == b'_' {
            while i < b.len() && (b[i].is_ascii_alphanumeric() || b[i] == b'_') {
                i += 1;
            }
            let word = &src[start..i];
            let lower_tail = |prefix: &str, allow_empty: bool| {
                word.strip_prefix(prefix).is_some_and(|t| {
                    (allow_empty || !t.is_empty())
                        && t.bytes()
                            .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == b'_')
                })
            };
            let kind = if word == "per_frame" {
                Tok::PerFrame
            } else if word == "per_vertex" {
                Tok::PerVertex
            } else if lower_tail("per_frame", false) {
                Tok::PerFrameUgly
            } else if lower_tail("per_vertex", false) || lower_tail("per_pixel", true) {
                Tok::PerVertexUgly
            } else if word == "imagefiles" {
                mode = Mode::FileNames1;
                Tok::ImageFiles
            } else if word.len() == 10
                && word.starts_with("imagefile")
                && (b'1'..=b'9').contains(&word.as_bytes()[9])
            {
                mode = Mode::FileName1;
                Tok::ImageFile((word.as_bytes()[9] - b'0') as u32)
            } else if let Some(kw) = Kw::from_word(word) {
                Tok::Kw(kw)
            } else {
                Tok::Ident(word.to_string())
            };
            push(kind);
            continue;
        }
        if c == b'"' {
            let (s, next) = scan_string(src, i).ok_or(LexError {
                line,
                message: "unterminated string".into(),
            })?;
            i = next;
            push(Tok::Str(s));
            continue;
        }
        let two = if i + 1 < b.len() { &src[i..i + 2] } else { "" };
        let (kind, len) = match two {
            "==" => (Tok::Eq, 2),
            "!=" => (Tok::Ne, 2),
            "<=" => (Tok::Le, 2),
            ">=" => (Tok::Ge, 2),
            "&&" => (Tok::AndAnd, 2),
            "||" => (Tok::OrOr, 2),
            _ => match c {
                b'+' => (Tok::Plus, 1),
                b'-' => (Tok::Minus, 1),
                b'*' => (Tok::Star, 1),
                b'/' => (Tok::Slash, 1),
                b'%' => (Tok::Percent, 1),
                b'(' => (Tok::LParen, 1),
                b')' => (Tok::RParen, 1),
                b'{' => (Tok::LBrace, 1),
                b'}' => (Tok::RBrace, 1),
                b'?' => (Tok::Question, 1),
                b':' => (Tok::Colon, 1),
                b'!' => (Tok::Not, 1),
                b'<' => (Tok::Lt, 1),
                b'>' => (Tok::Gt, 1),
                b',' => (Tok::Comma, 1),
                b'=' => (Tok::Assign, 1),
                b';' => (Tok::Semi, 1),
                _ => {
                    let ch = src[i..].chars().next().unwrap_or('?');
                    return err(line, format!("unexpected character {ch:?}"));
                }
            },
        };
        i += len;
        push(kind);
    }
    out.push(Token {
        kind: Tok::Eof,
        line,
    });
    Ok(out)
}

/// Convert a numeric literal exactly like `get_constant()` in scanner.re:
/// digits are accumulated in `f32`, one at a time. Built-in equations
/// (`finish-pvv.fnp`) are compiled through the same scanner, so their
/// constants must be produced this way too.
pub fn parse_constant(text: &str) -> f32 {
    let b = text.as_bytes();
    let mut v: f32 = 0.0;
    let mut i = 0;
    while i < b.len() && b[i].is_ascii_digit() {
        v = v * 10.0 + (b[i] - b'0') as f32;
        i += 1;
    }
    if i < b.len() && b[i] == b'.' {
        i += 1;
        let mut m: f32 = 1.0;
        while i < b.len() && b[i].is_ascii_digit() {
            m /= 10.0;
            v += m * (b[i] - b'0') as f32;
            i += 1;
        }
    }
    v
}

/// Scan a `"..."` string starting at `i`; backslash escapes the next char.
fn scan_string(src: &str, i: usize) -> Option<(String, usize)> {
    let b = src.as_bytes();
    let mut j = i + 1;
    let mut s = String::new();
    while j < b.len() {
        match b[j] {
            b'"' => return Some((s, j + 1)),
            b'\\' if j + 1 < b.len() => {
                s.push(b[j + 1] as char);
                j += 2;
            }
            b'\n' | b'\r' | b'\t' | 0 => return None,
            c => {
                s.push(c as char);
                j += 1;
            }
        }
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    fn kinds(s: &str) -> Vec<Tok> {
        tokenize(s).unwrap().into_iter().map(|t| t.kind).collect()
    }

    #[test]
    fn keywords_need_exact_match() {
        assert_eq!(
            kinds("sin sinx"),
            vec![Tok::Kw(Kw::Sin), Tok::Ident("sinx".into()), Tok::Eof]
        );
    }

    #[test]
    fn section_tags() {
        assert_eq!(kinds("per_frame_12=")[0], Tok::PerFrameUgly);
        assert_eq!(kinds("per_pixel=")[0], Tok::PerVertexUgly);
        assert_eq!(kinds("per_frame:")[0], Tok::PerFrame);
    }

    #[test]
    fn constants_accumulate_like_c() {
        assert_eq!(
            kinds("1.031000")[0],
            Tok::Constant({
                let mut v = 1.0f32;
                let mut m = 1.0f32;
                for d in [0u8, 3, 1, 0, 0, 0] {
                    m /= 10.0;
                    v += m * d as f32;
                }
                v
            })
        );
    }

    #[test]
    fn image_file_lists() {
        let k = kinds("imagefiles = a:foo bar.png, \"x.png\"\nzoom=1");
        assert_eq!(
            k,
            vec![
                Tok::ImageFiles,
                Tok::Assign,
                Tok::Tag("a".into()),
                Tok::FileName("foo bar.png".into()),
                Tok::Comma,
                Tok::Str("x.png".into()),
                Tok::Ident("zoom".into()),
                Tok::Assign,
                Tok::Constant(1.0),
                Tok::Eof
            ]
        );
    }
}
