//! The bitstream container: fixed and variable-width fields, blocks, abbreviations.
//!
//! Reading past the end never fails on the spot: it gives zeros and leaves the position beyond the end, which
//! [`Cursor::next`] and [`Cursor::check`] report. That keeps the field readers free of any `Result`.

/// Boxed so that `Result`s stay small on the hot paths.
pub struct Error(pub Box<String>);
pub type R<T> = Result<T, Error>;

impl From<String> for Error {
    #[cold]
    fn from(s: String) -> Error {
        Error(Box::new(s))
    }
}
impl std::fmt::Display for Error {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.0)
    }
}

#[cold]
#[inline(never)]
pub fn bad<T>(what: impl Into<String>) -> R<T> {
    Err(what.into().into())
}
#[cold]
#[inline(never)]
pub fn truncated<T>() -> R<T> {
    bad("bitcode: truncated or corrupt stream")
}

#[derive(Copy, Clone, PartialEq, Debug)]
enum Kind {
    Literal,
    Fixed,
    Vbr,
    Array,
    Char6,
    Blob,
}

#[derive(Copy, Clone, Debug)]
struct Field {
    kind: Kind,
    width: u8,
    literal: u64,
}

/// How the fields of one kind of record are laid out.
#[derive(Clone, Debug, Default)]
pub struct Abbrev {
    fields: Vec<Field>,
}

/// Abbreviations given by the BLOCKINFO block, by block id.
#[derive(Default)]
pub struct BlockInfo {
    blocks: [Vec<Abbrev>; 32],
}

impl BlockInfo {
    pub fn get(&self, id: u32) -> &[Abbrev] {
        self.blocks.get(id as usize).map_or(&[], |b| b)
    }
}

/// The current record. One is reused for a whole block or function.
#[derive(Default)]
pub struct Rec {
    pub v: Vec<u64>,
    /// Bytes of the blob, if there is one.
    pub blob: (usize, usize),
}

impl std::ops::Deref for Rec {
    type Target = [u64];
    #[inline(always)]
    fn deref(&self) -> &[u64] {
        &self.v
    }
}

impl Rec {
    /// Field `i`, or 0 when the record is shorter (what LLVM does for optional trailing fields).
    #[inline(always)]
    pub fn at(&self, i: usize) -> u64 {
        self.v.get(i).copied().unwrap_or(0)
    }
    pub fn bytes(&self) -> Vec<u8> {
        self.v.iter().map(|&c| c as u8).collect()
    }
}

/// A block being read.
pub struct Block<'i> {
    width: u32,
    /// Bit position of its end.
    pub end: usize,
    shared: &'i [Abbrev],
    own: Vec<Abbrev>,
}

impl<'i> Block<'i> {
    /// Shape of each abbreviation number, for the ones all blocks of that kind share.
    pub fn shapes(shared: &[Abbrev]) -> [Shape; 32] {
        let mut out = [Shape::Other; 32];
        for (o, a) in out[4..].iter_mut().zip(shared) {
            *o = a.shape();
        }
        out
    }
    pub const TOP: Block<'static> = Block { width: 2, end: usize::MAX, shared: &[], own: Vec::new() };
    #[inline(always)]
    fn abbrev(&self, id: u32) -> Option<&Abbrev> {
        let i = id as usize - 4;
        self.shared.get(i).or_else(|| self.own.get(i - self.shared.len()))
    }
}

/// The header of a nested block: enter it with [`Cursor::enter`] or go to `end`.
#[derive(Copy, Clone, Debug)]
pub struct Sub {
    pub id: u32,
    width: u32,
    pub start: usize,
    pub end: usize,
}

/// A record whose abbreviation is one of those LLVM always writes: read from a single word, without the [`Rec`]. The numbers are
/// widths of fixed fields. An abbreviation of another shape, or a value too large, goes the general way.
#[derive(Copy, Clone, PartialEq, Debug, Default)]
pub enum Shape {
    #[default]
    Other,
    Load(u32),
    Store,
    /// Flags, type; then an array of values.
    Gep(u32, u32),
    Br,
    CondBr,
    /// Width of the predicate.
    Cmp(u32),
    /// Type, operation.
    Cast(u32, u32),
    Bin(u32),
    BinFlags(u32, u32),
    RetVoid,
    Ret,
    Unreachable,
}

impl Abbrev {
    pub fn shape(&self) -> Shape {
        use Kind::*;
        let Some((&Field { kind: Literal, literal: code, .. }, rest)) = self.fields.split_first() else { return Shape::Other };
        let f: Vec<(Kind, u32)> = rest.iter().map(|f| (f.kind, f.width as u32)).collect();
        const V: (Kind, u32) = (Vbr, 6);
        // Together with a few small numbers, they must fit in the 57 bits read at once.
        let ok = |w: u32| w <= 24;
        match (code, &f[..]) {
            (20, &[V, (Fixed, t), (Vbr, 4), (Fixed, 1)]) if ok(t) => Shape::Load(t),
            (44, &[V, V, (Vbr, 4), (Fixed, 1)]) => Shape::Store,
            (43, &[(Fixed, n), (Fixed, t), (Array, 0), V]) if ok(n + t) => Shape::Gep(n, t),
            (11, &[V]) => Shape::Br,
            (11, &[V, V, V]) => Shape::CondBr,
            (28, &[V, V, (Fixed, p)]) if ok(p) => Shape::Cmp(p),
            (3, &[V, (Fixed, t), (Fixed, o)]) if ok(t + o) => Shape::Cast(t, o),
            (2, &[V, V, (Fixed, o)]) if ok(o) => Shape::Bin(o),
            (2, &[V, V, (Fixed, o), (Fixed, n)]) if ok(o + n) => Shape::BinFlags(o, n),
            (10, &[]) => Shape::RetVoid,
            (10, &[V]) => Shape::Ret,
            (15, &[]) => Shape::Unreachable,
            _ => Shape::Other,
        }
    }
}

/// Fields read one after the other from a word already in a register.
#[derive(Copy, Clone, Default)]
pub struct Word {
    bits: u64,
    used: u32,
}

impl Word {
    #[inline(always)]
    pub fn fixed(&mut self, n: u32) -> u64 {
        let v = self.bits & ((1 << n) - 1);
        self.bits >>= n;
        self.used += n;
        v
    }
    /// A VBR6 of four pieces at most. A longer one makes [`Word::fits`] false.
    #[inline(always)]
    pub fn vbr6(&mut self) -> u64 {
        let end = (!self.bits & 0x82_0820).trailing_zeros();
        let w = self.bits & (1u64.wrapping_shl(end)).wrapping_sub(1);
        self.bits = self.bits.wrapping_shr(end + 1);
        self.used += end + 1;
        let w = (w & 0x01_f01f) | (w & 0x7c_07c0) >> 1;
        (w & 0x3ff) | (w & 0x3f_f000) >> 2
    }
    /// A VBR4 of two pieces at most, likewise.
    #[inline(always)]
    pub fn vbr4(&mut self) -> u64 {
        let end = (!self.bits & 0x88).trailing_zeros();
        let w = self.bits & (1u64.wrapping_shl(end)).wrapping_sub(1);
        self.bits = self.bits.wrapping_shr(end + 1);
        self.used += end + 1;
        (w & 7) | (w & 0x70) >> 1
    }
    /// Did everything come from the bits that were there?
    #[inline(always)]
    pub fn fits(&self) -> bool {
        self.used <= 57
    }
}

pub enum Entry {
    End,
    Block(Sub),
    /// A record with that code; its fields are in the [`Rec`].
    Record(u32),
}

#[derive(Clone)]
pub struct Cursor<'a> {
    pub data: &'a [u8],
    /// In bits.
    pub pos: usize,
}

/// Far beyond any end, and far from overflowing.
const LOST: usize = usize::MAX / 4;

impl<'a> Cursor<'a> {
    pub fn new(data: &'a [u8], pos: usize) -> Cursor<'a> {
        Cursor { data, pos }
    }
    /// At least 57 bits from the current position.
    #[inline(always)]
    fn peek(&self) -> u64 {
        let at = self.pos >> 3;
        let w = match self.data.get(at..at + 8) {
            Some(b) => u64::from_le_bytes(b.try_into().unwrap()),
            None => self.peek_end(at),
        };
        w >> (self.pos & 7)
    }
    #[cold]
    #[inline(never)]
    fn peek_end(&self, at: usize) -> u64 {
        let mut w = [0; 8];
        if let Some(rest) = self.data.get(at..) {
            let n = rest.len().min(8);
            w[..n].copy_from_slice(&rest[..n]);
        }
        u64::from_le_bytes(w)
    }
    /// The next bits, starting with the number of an abbreviation, which is given apart.
    #[inline(always)]
    pub fn word(&self, block: &Block) -> (usize, Word) {
        let mut w = Word { bits: self.peek(), used: 0 };
        (w.fixed(block.width) as usize, w)
    }
    /// Goes past what was read from a word.
    #[inline(always)]
    pub fn take(&mut self, w: Word) {
        self.pos += w.used as usize;
    }
    /// `n` is 32 at most.
    #[inline(always)]
    pub fn fixed(&mut self, n: u32) -> u64 {
        let v = self.peek() & ((1u64 << n) - 1);
        self.pos += n as usize;
        v
    }
    /// `n` is 2 to 32.
    #[inline(always)]
    pub fn vbr(&mut self, n: u32) -> u64 {
        let w = self.peek();
        let more = 1u64 << (n - 1);
        if w & more == 0 {
            self.pos += n as usize;
            return w & (more - 1);
        }
        self.vbr_long(n)
    }
    #[inline(never)]
    fn vbr_long(&mut self, n: u32) -> u64 {
        let more = 1u64 << (n - 1);
        let (mut v, mut shift) = (0u64, 0);
        loop {
            let c = self.fixed(n);
            if shift < 64 {
                v |= (c & (more - 1)) << shift;
            }
            if c & more == 0 {
                return v;
            }
            shift += n - 1;
            if shift > 64 + 32 {
                self.pos = LOST;
                return 0;
            }
        }
    }
    /// The most common field by far: up to eight pieces without a loop nor an unpredictable branch.
    #[inline(always)]
    pub fn vbr6(&mut self) -> u64 {
        // The low bits of 12-bit, then 24-bit groups.
        const G12: u64 = 1 | 1 << 12 | 1 << 24 | 1 << 36;
        const G24: u64 = 1 | 1 << 24;
        let w = self.peek();
        // The continuation bit of the last piece.
        let end = (!w & (0x820 * G12)).trailing_zeros();
        if end >= 48 {
            return self.vbr_long(6);
        }
        self.pos += end as usize + 1;
        // Bring the 5-bit pieces together: by two, by four, by eight.
        let w = w & ((1 << end) - 1);
        let w = (w & (0x1f * G12)) | (w & (0x7c0 * G12)) >> 1;
        let w = (w & (0x3ff * G24)) | (w & (0x3f_f000 * G24)) >> 2;
        (w & 0xf_ffff) | (w & 0xf_ffff << 24) >> 4
    }
    /// Fills `out` with VBR6 fields. All those that end in a word are found at once, from their last pieces: nothing waits for the
    /// length of the field before.
    #[inline(always)]
    fn many_vbr6(&mut self, out: &mut [std::mem::MaybeUninit<u64>]) {
        const STOPS: u64 = 0x820 * (1 | 1 << 12 | 1 << 24 | 1 << 36);
        const G12: u64 = 1 | 1 << 12 | 1 << 24 | 1 << 36;
        const G24: u64 = 1 | 1 << 24;
        let mut out = out.iter_mut();
        while !out.as_slice().is_empty() {
            let w = self.peek();
            let mut stops = !w & STOPS;
            if stops == 0 {
                let v = self.vbr_long(6);
                out.next().unwrap().write(v);
                continue;
            }
            let mut start = 0;
            while stops != 0 {
                let Some(o) = out.next() else { break };
                let end = stops.trailing_zeros();
                stops &= stops - 1;
                let v = (w & ((1 << end) - 1)) >> start;
                start = end + 1;
                let v = (v & (0x1f * G12)) | (v & (0x7c0 * G12)) >> 1;
                let v = (v & (0x3ff * G24)) | (v & (0x3f_f000 * G24)) >> 2;
                o.write((v & 0xf_ffff) | (v & 0xf_ffff << 24) >> 4);
            }
            self.pos += start as usize;
        }
    }
    fn align(&mut self) {
        self.pos = (self.pos + 31) & !31;
    }
    pub fn check(&self) -> R<()> {
        if self.pos > self.data.len() * 8 { truncated() } else { Ok(()) }
    }

    pub fn enter<'i>(&mut self, sub: Sub, info: &'i BlockInfo) -> Block<'i> {
        self.pos = sub.start;
        Block { width: sub.width, end: sub.end, shared: info.get(sub.id), own: Vec::new() }
    }

    /// The next entry of a block. Definitions of abbreviations are handled here.
    #[inline(always)]
    pub fn next(&mut self, block: &mut Block, rec: &mut Rec) -> R<Entry> {
        loop {
            if let Some(code) = self.record(block, rec)? {
                return Ok(Entry::Record(code));
            }
            if let Some(e) = self.structure(block)? {
                return Ok(e);
            }
        }
    }
    /// The next entry if it is a record. Otherwise stays where it is.
    #[inline(always)]
    pub fn record(&mut self, block: &Block, rec: &mut Rec) -> R<Option<u32>> {
        let id = self.fixed(block.width) as u32;
        let code = if id > 3 {
            let Some(a) = block.abbrev(id) else { return truncated() };
            self.abbreviated(a, rec)?
        } else if id == 3 {
            self.plain(rec)?
        } else {
            self.pos -= block.width as usize;
            return Ok(None);
        };
        if self.pos > block.end { truncated() } else { Ok(Some(code)) }
    }
    #[inline(never)]
    pub fn structure(&mut self, block: &mut Block) -> R<Option<Entry>> {
        match self.fixed(block.width) {
            0 => {
                self.align();
                // A block that ends early or late is a broken one.
                if self.pos != block.end {
                    return truncated();
                }
                Ok(Some(Entry::End))
            }
            1 => {
                let id = self.vbr(8) as u32;
                let width = self.vbr(4);
                self.align();
                let words = self.fixed(32) as usize;
                let sub = Sub { id, width: width as u32, start: self.pos, end: self.pos + words * 32 };
                if !(2..=32).contains(&width) || sub.end > block.end.min(self.data.len() * 8) {
                    return truncated();
                }
                Ok(Some(Entry::Block(sub)))
            }
            _ => {
                let a = self.define()?;
                block.own.push(a);
                Ok(None)
            }
        }
    }
    fn define(&mut self) -> R<Abbrev> {
        let n = self.vbr(5);
        let mut fields = Vec::new();
        for i in 0..n {
            self.check()?;
            let in_array = matches!(fields.last(), Some(Field { kind: Kind::Array, .. }));
            if self.fixed(1) != 0 {
                if in_array {
                    return truncated();
                }
                fields.push(Field { kind: Kind::Literal, width: 0, literal: self.vbr(8) });
                continue;
            }
            let kind = match self.fixed(3) {
                1 => Kind::Fixed,
                2 => Kind::Vbr,
                3 => Kind::Array,
                4 => Kind::Char6,
                5 => Kind::Blob,
                _ => return truncated(),
            };
            let mut f = Field { kind, width: 0, literal: 0 };
            if matches!(kind, Kind::Fixed | Kind::Vbr) {
                let w = self.vbr(5);
                if w > 32 || (w == 1 && kind == Kind::Vbr) {
                    return truncated();
                }
                f.width = w as u8;
                if w == 0 {
                    f.kind = Kind::Literal;
                }
            }
            // The code comes first and is a number; an array is the second to last field, a blob the last one.
            let ok = match kind {
                Kind::Array => i > 0 && i + 2 == n,
                Kind::Blob => i > 0 && i + 1 == n,
                _ => true,
            };
            if !ok || (in_array && !matches!(f.kind, Kind::Fixed | Kind::Vbr | Kind::Char6)) {
                return truncated();
            }
            fields.push(f);
        }
        if fields.is_empty() || matches!(fields.last(), Some(Field { kind: Kind::Array, .. })) {
            return truncated();
        }
        Ok(Abbrev { fields })
    }

    /// A record without abbreviation: its code, its length and its fields, all VBR6.
    #[inline(always)]
    fn plain(&mut self, rec: &mut Rec) -> R<u32> {
        let code = self.vbr6() as u32;
        let n = self.vbr6() as usize;
        rec.v.clear();
        // Six bits at least for each field.
        if n > (self.data.len() * 8).saturating_sub(self.pos) / 6 {
            return truncated();
        }
        rec.v.reserve(n);
        self.many_vbr6(&mut rec.v.spare_capacity_mut()[..n]);
        // SAFETY: that wrote the first `n` elements.
        unsafe { rec.v.set_len(n) };
        Ok(code)
    }
    #[inline(always)]
    fn scalar(&mut self, f: Field) -> u64 {
        match f.kind {
            Kind::Literal => f.literal,
            Kind::Fixed => self.fixed(f.width as u32),
            Kind::Vbr if f.width == 6 => self.vbr6(),
            Kind::Vbr => self.vbr(f.width as u32),
            _ => char6(self.fixed(6)),
        }
    }
    #[inline(always)]
    fn abbreviated(&mut self, a: &Abbrev, rec: &mut Rec) -> R<u32> {
        let (first, rest) = a.fields.split_first().unwrap();
        let code = self.scalar(*first) as u32;
        rec.v.clear();
        for (i, &f) in rest.iter().enumerate() {
            match f.kind {
                Kind::Array => {
                    self.array(rest[i + 1], rec)?;
                    break;
                }
                Kind::Blob => {
                    let n = self.vbr6() as usize;
                    self.align();
                    let at = self.pos / 8;
                    if self.pos > self.data.len() * 8 || n > self.data.len() - at {
                        return truncated();
                    }
                    rec.blob = (at, at + n);
                    self.pos = (at + n) * 8;
                    self.align();
                }
                _ => {
                    let v = self.scalar(f);
                    rec.v.push(v);
                }
            }
        }
        Ok(code)
    }
    #[inline(always)]
    fn array(&mut self, f: Field, rec: &mut Rec) -> R<()> {
        let n = self.vbr6() as usize;
        let width = if f.kind == Kind::Char6 { 6 } else { f.width as usize };
        if n > (self.data.len() * 8).saturating_sub(self.pos) / width {
            return truncated();
        }
        rec.v.reserve(n);
        if f.kind == Kind::Vbr && f.width == 6 {
            let had = rec.v.len();
            self.many_vbr6(&mut rec.v.spare_capacity_mut()[..n]);
            // SAFETY: that wrote `n` more elements.
            unsafe { rec.v.set_len(had + n) };
        } else {
            rec.v.extend((0..n).map(|_| self.scalar(f)));
        }
        Ok(())
    }

    /// Reads the BLOCKINFO block.
    pub fn block_info(&mut self, sub: Sub, info: &mut BlockInfo) -> R<()> {
        self.pos = sub.start;
        let mut rec = Rec::default();
        let mut current: Option<usize> = None;
        loop {
            match self.fixed(sub.width) {
                0 => {
                    self.pos = sub.end;
                    return self.check();
                }
                2 => {
                    let a = self.define()?;
                    let Some(id) = current else { return truncated() };
                    // LLVM has 27 kinds of blocks: those of others are skipped anyway.
                    if let Some(list) = info.blocks.get_mut(id) {
                        list.push(a);
                    }
                }
                3 => {
                    // SETBID; the others only give names.
                    if self.plain(&mut rec)? == 1 {
                        current = Some(rec.at(0) as usize);
                    }
                }
                _ => return truncated(),
            }
            if self.pos > sub.end {
                return truncated();
            }
        }
    }
}

#[inline(always)]
fn char6(v: u64) -> u64 {
    b"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._"[v as usize & 63] as u64
}

/// Numbers are stored with their sign in the lowest bit.
#[inline(always)]
pub const fn signed(v: u64) -> i64 {
    if v & 1 == 0 {
        (v >> 1) as i64
    } else if v == 1 {
        // "-0" is the smallest integer.
        i64::MIN
    } else {
        ((v >> 1) as i64).wrapping_neg()
    }
}

#[cfg(test)]
pub mod tests {
    use super::*;

    /// Writes fields the way LLVM does, to read them back.
    #[derive(Default)]
    pub struct W {
        bits: Vec<bool>,
    }
    impl W {
        pub fn fixed(&mut self, v: u64, n: u32) {
            self.bits.extend((0..n).map(|i| v >> i & 1 != 0));
        }
        pub fn vbr(&mut self, mut v: u64, n: u32) {
            let more = 1 << (n - 1);
            while v >= more {
                self.fixed(v & (more - 1) | more, n);
                v >>= n - 1;
            }
            self.fixed(v, n);
        }
        fn align(&mut self) {
            self.bits.resize(self.bits.len().next_multiple_of(32), false);
        }
        /// A block of plain records, inside one whose abbreviation numbers take `width` bits.
        pub fn block(&mut self, width: u32, id: u64, inside: impl FnOnce(&mut W)) {
            self.fixed(1, width);
            self.vbr(id, 8);
            self.vbr(3, 4);
            self.align();
            let mut w = W::default();
            inside(&mut w);
            w.fixed(0, 3);
            w.align();
            self.fixed(w.bits.len() as u64 / 32, 32);
            self.bits.extend(w.bits);
        }
        pub fn record(&mut self, code: u64, fields: &[u64]) {
            self.fixed(3, 3);
            self.vbr(code, 6);
            self.vbr(fields.len() as u64, 6);
            fields.iter().for_each(|&f| self.vbr(f, 6));
        }
        pub fn bytes(&self) -> Vec<u8> {
            self.bits.chunks(8).map(|c| c.iter().rev().fold(0, |a, &b| a << 1 | b as u8)).collect()
        }
    }

    #[test]
    fn fields() {
        let mut values = vec![0u64, 1, 31, 32, 33, 1023, 1024, u32::MAX as u64, 1 << 39, (1 << 40) - 1, 1 << 40, u64::MAX];
        let mut x = 88172645463325252u64;
        for i in 0..3000 {
            x ^= x << 13;
            x ^= x >> 7;
            x ^= x << 17;
            values.push(x >> (i % 64));
        }
        let mut w = W::default();
        for (i, &v) in values.iter().enumerate() {
            w.vbr(v, 6);
            w.vbr(v, 2 + (i as u32 % 31));
            w.fixed(v, 1 + (i as u32 % 32));
        }
        let bytes = w.bytes();
        let mut c = Cursor::new(&bytes, 0);
        for (i, &v) in values.iter().enumerate() {
            assert_eq!(c.vbr6(), v);
            assert_eq!(c.vbr(2 + (i as u32 % 31)), v);
            assert_eq!(c.fixed(1 + (i as u32 % 32)), v & ((1u64 << (1 + i % 32)) - 1));
        }
        assert!(c.check().is_ok());
        c.fixed(32);
        assert!(c.check().is_err());
    }

    #[test]
    fn endless_vbr() {
        let mut c = Cursor::new(&[0xff; 64], 0);
        c.vbr6();
        assert!(c.check().is_err());
    }

    #[test]
    fn signs() {
        assert_eq!([signed(0), signed(1), signed(2), signed(3), signed(u64::MAX)], [0, i64::MIN, 1, -1, -(i64::MAX)]);
    }
}
