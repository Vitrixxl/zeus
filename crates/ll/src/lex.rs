//! Lexer over bytes, one token ahead. A token is a kind and a range of the text: nothing is copied.

#[derive(Copy, Clone, PartialEq, Eq, Debug)]
#[repr(u8)]
pub enum K {
    Eof,
    /// Keyword, opcode, type.
    Word,
    /// `name:` (the colon is swallowed).
    Label,
    /// `%name`, `@name`, `$name`: the range leaves out the sigil and the quotes.
    Local,
    Global,
    Comdat,
    /// `!name`, `!12`, and a lone `!` (Punct).
    MetaName,
    MetaNum,
    /// `#12`
    AttrNum,
    /// A number, or a float in any notation.
    Num,
    Str,
    /// `c"..."`
    CStr,
    /// `...`
    Dots,
    /// The byte itself is [`Lex::p`].
    Punct,
}

#[derive(Copy, Clone)]
pub struct Lex<'a> {
    pub s: &'a [u8],
    /// Where the next token will be looked for.
    pub at: usize,
    pub k: K,
    /// The byte of a Punct, 0 for anything else.
    pub p: u8,
    /// End of the previous token.
    pub from: usize,
    /// First byte of the current token.
    pub start: usize,
    /// Range of its text, without sigil nor quotes.
    pub a: usize,
    pub b: usize,
}

const SPACE: u8 = 1;
const IDENT: u8 = 2;
const DIGIT: u8 = 4;
/// What each byte can be part of.
static CLASS: [u8; 256] = {
    let mut t = [0u8; 256];
    let mut i = 0;
    while i < 256 {
        let c = i as u8;
        if c.is_ascii_digit() {
            t[i] = IDENT | DIGIT;
        } else if c.is_ascii_alphabetic() || c == b'-' || c == b'$' || c == b'.' || c == b'_' {
            t[i] = IDENT;
        } else if c == b' ' || c == b'\t' || c == b'\n' || c == b'\r' {
            t[i] = SPACE;
        }
        i += 1;
    }
    t
};

const LOW: u64 = 0x0101_0101_0101_0101;

/// First position of `c` from `at` on, or the length.
#[inline]
pub fn find(s: &[u8], mut at: usize, c: u8) -> usize {
    let pat = LOW * c as u64;
    while let Some(w) = s.get(at..at + 8) {
        let x = u64::from_le_bytes(w.try_into().unwrap()) ^ pat;
        let hit = x.wrapping_sub(LOW) & !x & (LOW << 7);
        if hit != 0 {
            return at + hit.trailing_zeros() as usize / 8;
        }
        at += 8;
    }
    while at < s.len() && s[at] != c {
        at += 1;
    }
    at
}

/// A keyword as an integer: itself, zero-padded, up to 8 bytes; its first and last 8 bytes mixed when it is longer.
pub const fn key(w: &[u8]) -> u64 {
    const fn load(w: &[u8], at: usize, n: usize) -> u64 {
        let (mut r, mut i) = (0, 0);
        while i < n {
            r |= (w[at + i] as u64) << (8 * i);
            i += 1;
        }
        r
    }
    if w.len() <= 8 {
        load(w, 0, w.len())
    } else {
        load(w, 0, 8) ^ load(w, w.len() - 8, 8).wrapping_mul(0x9e37_79b9_7f4a_7c15) ^ (w.len() as u64) << 56
    }
}

impl<'a> Lex<'a> {
    pub fn new(s: &'a [u8], at: usize) -> Lex<'a> {
        let mut l = Lex { s, at, k: K::Eof, p: 0, from: at, start: at, a: at, b: at };
        l.next();
        l
    }
    #[inline]
    fn byte(&self, i: usize) -> u8 {
        if i < self.s.len() { self.s[i] } else { 0 }
    }
    #[inline]
    fn class(&self, i: usize) -> u8 {
        CLASS[self.byte(i) as usize]
    }
    #[inline]
    fn ident_end(&self, mut i: usize) -> usize {
        while self.class(i) & IDENT != 0 {
            i += 1;
        }
        i
    }
    /// The text of the current token.
    #[inline]
    pub fn text(&self) -> &'a [u8] {
        &self.s[self.a..self.b]
    }
    /// Is the current token the first one of its line?
    pub fn new_line(&self) -> bool {
        self.s[self.from..self.start].contains(&b'\n')
    }
    /// [`key`] of the current token.
    #[inline]
    pub fn key(&self) -> u64 {
        let n = self.b - self.a;
        if n <= 8 && self.a + 8 <= self.s.len() {
            let w = u64::from_le_bytes(self.s[self.a..self.a + 8].try_into().unwrap());
            return if n == 0 { 0 } else { w & (u64::MAX >> (64 - 8 * n)) };
        }
        key(self.text())
    }

    /// Reads the next token.
    #[inline]
    pub fn next(&mut self) {
        let mut i = self.at;
        self.from = i;
        loop {
            while self.class(i) & SPACE != 0 {
                i += 1;
            }
            match self.byte(i) {
                b';' => i = find(self.s, i, b'\n'),
                b'/' if self.byte(i + 1) == b'*' => {
                    i = find(self.s, i + 2, b'/');
                    while i < self.s.len() && self.s[i - 1] != b'*' {
                        i = find(self.s, i + 1, b'/');
                    }
                    i = (i + 1).min(self.s.len());
                }
                _ => break,
            }
        }
        self.p = 0;
        (self.start, self.a) = (i, i);
        let c = self.byte(i);
        match c {
            b'%' => self.name(K::Local, i + 1),
            b'@' => self.name(K::Global, i + 1),
            b'a'..=b'z' | b'A'..=b'Z' | b'_' | b'$' => {
                if c == b'$' {
                    // `$"name"` or `$name`, unless it is a label.
                    let e = self.ident_end(i);
                    if self.byte(e) != b':' {
                        return self.name(K::Comdat, i + 1);
                    }
                }
                if c == b'c' && self.byte(i + 1) == b'"' {
                    return self.string(K::CStr, i + 1);
                }
                self.word(i);
            }
            b'0'..=b'9' | b'-' | b'+' => self.number(i),
            b'!' => {
                if self.class(i + 1) & DIGIT != 0 {
                    let mut e = i + 1;
                    while self.class(e) & DIGIT != 0 {
                        e += 1;
                    }
                    (self.k, self.a, self.b, self.at) = (K::MetaNum, i + 1, e, e);
                } else if self.class(i + 1) & IDENT != 0 {
                    // Escapes such as `\2E` do not happen in the names we look for.
                    let mut e = i + 1;
                    while self.class(e) & IDENT != 0 || self.byte(e) == b'\\' {
                        e += 1;
                    }
                    (self.k, self.a, self.b, self.at) = (K::MetaName, i + 1, e, e);
                } else {
                    self.punct(i);
                }
            }
            b'#' if self.class(i + 1) & DIGIT != 0 => {
                let e = self.ident_end(i + 1);
                (self.k, self.a, self.b, self.at) = (K::AttrNum, i + 1, e, e);
            }
            b'"' => {
                self.string(K::Str, i);
                if self.byte(self.at) == b':' {
                    self.k = K::Label;
                    self.at += 1;
                }
            }
            b'.' => {
                if self.s[i..].starts_with(b"...") {
                    (self.k, self.b, self.at) = (K::Dots, i + 3, i + 3);
                } else {
                    self.word(i);
                }
            }
            0 if i >= self.s.len() => (self.k, self.b, self.at) = (K::Eof, i, i),
            _ => self.punct(i),
        }
    }
    fn punct(&mut self, i: usize) {
        (self.k, self.p, self.b, self.at) = (K::Punct, self.s[i], i + 1, i + 1);
    }
    #[inline]
    fn word(&mut self, i: usize) {
        let e = self.ident_end(i);
        (self.k, self.b, self.at) = (K::Word, e, e);
        if self.byte(e) == b':' {
            self.k = K::Label;
            self.at = e + 1;
        }
    }
    #[inline]
    fn name(&mut self, k: K, i: usize) {
        if self.byte(i) == b'"' {
            return self.string(k, i);
        }
        let e = self.ident_end(i);
        (self.k, self.a, self.b, self.at) = (k, i, e, e);
    }
    /// From the opening quote at `i`.
    fn string(&mut self, k: K, i: usize) {
        let e = find(self.s, i + 1, b'"');
        (self.k, self.a, self.b, self.at) = (k, i + 1, e, (e + 1).min(self.s.len()));
    }
    fn number(&mut self, i: usize) {
        let mut e = i + 1;
        loop {
            let c = self.byte(e);
            // The sign of an exponent, but not in hexadecimal.
            let exponent = matches!(c, b'+' | b'-') && self.s[e - 1] == b'e' && !self.s[i..e].contains(&b'x');
            if !(c.is_ascii_alphanumeric() || c == b'.' || c == b'_' || exponent) {
                break;
            }
            e += 1;
        }
        (self.k, self.b, self.at) = (K::Num, e, e);
        // A numbered block, or a label that starts like a number.
        let l = self.ident_end(i);
        if self.byte(l) == b':' {
            (self.k, self.b, self.at) = (K::Label, l, l + 1);
        }
    }
}

/// The bytes of a string token: `\\` is a backslash, `\xx` a byte in hexadecimal.
pub fn unescape(s: &[u8], out: &mut Vec<u8>) {
    let hex = |c: u8| (c as char).to_digit(16).map(|d| d as u8);
    let mut i = 0;
    while i < s.len() {
        let e = find(s, i, b'\\');
        out.extend_from_slice(&s[i..e]);
        i = e;
        if i >= s.len() {
            break;
        }
        if let (Some(&h), Some(&l)) = (s.get(i + 1), s.get(i + 2))
            && let (Some(h), Some(l)) = (hex(h), hex(l))
        {
            out.push(h << 4 | l);
            i += 3;
        } else {
            out.push(b'\\');
            i += if s.get(i + 1) == Some(&b'\\') { 2 } else { 1 };
        }
    }
}

/// Names of a scope to numbers. Clearing it costs nothing.
pub struct Names {
    slots: Vec<Slot>,
    len: usize,
    era: u32,
}

#[derive(Copy, Clone, Default)]
struct Slot {
    era: u32,
    hash: u32,
    at: u32,
    len: u32,
    val: u32,
}

#[inline]
fn hash(name: &[u8]) -> u32 {
    let mut h = name.len() as u64;
    let mut c = name;
    while let Some((w, rest)) = c.split_first_chunk::<8>() {
        h = zeus_ir::util::mix(h.rotate_left(23), u64::from_le_bytes(*w));
        c = rest;
    }
    // The last bytes, without a loop when there are 8 before the end.
    if !c.is_empty() {
        let w = if name.len() >= 8 {
            u64::from_le_bytes(name[name.len() - 8..].try_into().unwrap())
        } else {
            c.iter().fold(0, |w, &b| w << 8 | b as u64)
        };
        h = zeus_ir::util::mix(h.rotate_left(23), w);
    }
    (h >> 32) as u32
}

impl Names {
    pub fn new() -> Names {
        Names { slots: vec![Slot::default(); 256], len: 0, era: 1 }
    }
    pub fn clear(&mut self) {
        self.era += 1;
        self.len = 0;
    }
    /// The number of a name, which is a piece of `text` at `at`. A new one gets `u32::MAX`, for the caller to set.
    #[inline]
    pub fn get(&mut self, text: &[u8], at: usize, end: usize) -> &mut u32 {
        if self.len * 2 >= self.slots.len() {
            self.grow();
        }
        let name = &text[at..end];
        let h = hash(name);
        let mask = self.slots.len() - 1;
        let mut i = h as usize & mask;
        loop {
            let s = self.slots[i];
            if s.era != self.era {
                self.slots[i] = Slot { era: self.era, hash: h, at: at as u32, len: name.len() as u32, val: u32::MAX };
                self.len += 1;
                return &mut self.slots[i].val;
            }
            if s.hash == h && s.len as usize == name.len() && &text[s.at as usize..][..name.len()] == name {
                return &mut self.slots[i].val;
            }
            i = (i + 1) & mask;
        }
    }
    /// (start, end, number) of every name, in no particular order: for messages.
    pub fn iter(&self) -> impl Iterator<Item = (u32, u32, u32)> {
        self.slots.iter().filter(|s| s.era == self.era).map(|s| (s.at, s.at + s.len, s.val))
    }
    fn grow(&mut self) {
        let old = std::mem::take(&mut self.slots);
        self.slots = vec![Slot::default(); old.len() * 2];
        let mask = self.slots.len() - 1;
        for s in old.into_iter().filter(|s| s.era == self.era) {
            let mut i = s.hash as usize & mask;
            while self.slots[i].era == self.era {
                i = (i + 1) & mask;
            }
            self.slots[i] = s;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tokens() {
        let text = br#"%"a b" = add nsw /* no **/i32 -5, 0x1F ; comment
            $x "l": 12: foo.bar: !dbg !7 #3 c"\00" ... 1.5e+00, f0x1Fe +inf !"s" x-1"#;
        let mut l = Lex::new(text, 0);
        let mut got = Vec::new();
        while l.k != K::Eof {
            got.push((l.k, std::str::from_utf8(l.text()).unwrap()));
            l.next();
        }
        use K::*;
        let want = [
            (Local, "a b"),
            (Punct, "="),
            (Word, "add"),
            (Word, "nsw"),
            (Word, "i32"),
            (Num, "-5"),
            (Punct, ","),
            (Num, "0x1F"),
            (Comdat, "x"),
            (Label, "l"),
            (Label, "12"),
            (Label, "foo.bar"),
            (MetaName, "dbg"),
            (MetaNum, "7"),
            (AttrNum, "3"),
            (CStr, "\\00"),
            (Dots, "..."),
            (Num, "1.5e+00"),
            (Punct, ","),
            (Word, "f0x1Fe"),
            (Num, "+inf"),
            (Punct, "!"),
            (Str, "s"),
            (Word, "x-1"),
        ];
        assert_eq!(got, want);
    }

    #[test]
    fn names_and_strings() {
        let mut n = Names::new();
        let text: Vec<u8> = (0..1000).flat_map(|i| format!("{i:09}").into_bytes()).collect();
        for i in 0..1000 {
            *n.get(&text, i * 9, i * 9 + 9) = i as u32;
        }
        assert!((0..1000).all(|i| *n.get(&text, i * 9, i * 9 + 9) == i as u32));
        n.clear();
        assert_eq!(*n.get(&text, 0, 9), u32::MAX);
        let mut out = Vec::new();
        unescape(br"a\22\\b\5Cc\zz", &mut out);
        assert_eq!(out, b"a\"\\b\\c\\zz");
        assert_eq!((find(b"0123456789", 1, b'9'), find(b"0123456789", 1, b'x')), (9, 10));
    }
}
