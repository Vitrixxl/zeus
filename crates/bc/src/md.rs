//! Metadata, decoded on demand: a block is only indexed (from the index LLVM writes, when there is one), and debug
//! info is never looked at.
use crate::bits::{Block, BlockInfo, Cursor, Entry, R, Rec, Sub, bad, truncated};

pub const NONE: u32 = u32::MAX;

/// Record codes used here.
const VALUE: u32 = 2;
const NODE: u32 = 3;
const NAME: u32 = 4;
const DISTINCT_NODE: u32 = 5;

/// The metadata of the module or of one function. Ids go up in file order: strings first, then the rest.
#[derive(Default)]
pub struct MdBlock<'i> {
    /// Id of the first one in here.
    pub first: u32,
    /// Bytes of the file.
    strings: Vec<(u32, u32)>,
    /// Bit position of each record.
    nodes: Vec<usize>,
    block: Option<Block<'i>>,
    /// Names and ids of the elements of named metadata.
    pub named: Vec<(Vec<u8>, Vec<u32>)>,
}

/// A node, as far as Zeus cares.
#[derive(Copy, Clone, PartialEq, Debug)]
pub enum Md {
    /// Some node made of others: its operands are in the record, 0 for null or 1 + id.
    Node,
    /// Constant: value id.
    Value(u32),
    /// Debug info and the rest.
    Other,
}

impl<'i> MdBlock<'i> {
    pub fn len(&self) -> u32 {
        (self.strings.len() + self.nodes.len()) as u32
    }
    pub fn clear(&mut self) {
        self.strings.clear();
        self.nodes.clear();
        self.block = None;
        self.named.clear();
    }

    pub fn index(&mut self, cur: &mut Cursor, sub: Sub, info: &'i BlockInfo, rec: &mut Rec) -> R<()> {
        let mut block = cur.enter(sub, info);
        loop {
            let at = cur.pos;
            let Some(code) = cur.record(&block, rec)? else {
                match cur.structure(&mut block)? {
                    Some(Entry::End) => break,
                    Some(Entry::Block(s)) => cur.pos = s.end,
                    _ => {}
                }
                continue;
            };
            match code {
                35 => self.read_strings(cur, rec)?,
                // Global attachments, kinds, and the index met by a reader that did not jump over the nodes.
                36 | 6 | 39 => {}
                NAME => {
                    let name = rec.bytes();
                    match cur.next(&mut block, rec)? {
                        Entry::Record(10) => self.named.push((name, rec.iter().map(|&i| i as u32).collect())),
                        _ => return truncated(),
                    }
                }
                // INDEX_OFFSET: skips all the nodes at once.
                38 => {
                    let base = cur.pos;
                    let skip = rec.at(0) | rec.at(1) << 32;
                    if skip > (sub.end - base) as u64 {
                        return truncated();
                    }
                    cur.pos = base + skip as usize;
                    match cur.next(&mut block, rec)? {
                        Entry::Record(39) => {}
                        _ => return truncated(),
                    }
                    let mut pos = base;
                    self.nodes.reserve(rec.len());
                    for &d in rec.iter() {
                        if d > (sub.end - pos) as u64 {
                            return truncated();
                        }
                        pos += d as usize;
                        self.nodes.push(pos);
                    }
                }
                _ => self.nodes.push(at),
            }
        }
        self.block = Some(block);
        Ok(())
    }
    /// All strings of a block: [count, offset of the characters], blob of VBR6 lengths then characters.
    fn read_strings(&mut self, cur: &Cursor, rec: &Rec) -> R<()> {
        let (start, end) = rec.blob;
        let (n, chars) = (rec.at(0), rec.at(1));
        if !self.nodes.is_empty() || chars > (end - start) as u64 || n > chars * 8 / 6 || end > u32::MAX as usize {
            return truncated();
        }
        let mut at = start + chars as usize;
        let mut lens = Cursor::new(&cur.data[..at], start * 8);
        self.strings.reserve(n as usize);
        for _ in 0..n {
            let len = lens.vbr6() as usize;
            if len > end - at {
                return truncated();
            }
            self.strings.push((at as u32, len as u32));
            at += len;
        }
        lens.check()
    }

    /// Reads the operands of a node into the record.
    pub fn node(&self, data: &[u8], id: u32, rec: &mut Rec) -> R<Md> {
        let Some(at) = (id.wrapping_sub(self.first) as usize).checked_sub(self.strings.len()) else { return Ok(Md::Other) };
        let (Some(&pos), Some(block)) = (self.nodes.get(at), &self.block) else { return bad("bitcode: invalid metadata id") };
        match Cursor::new(data, pos).record(block, rec)? {
            Some(NODE | DISTINCT_NODE) => Ok(Md::Node),
            Some(VALUE) => Ok(Md::Value(rec.at(1) as u32)),
            Some(_) => Ok(Md::Other),
            None => truncated(),
        }
    }
    /// The code of a node whatever it is, with its fields in the record. `None` for a string.
    pub fn record(&self, data: &[u8], id: u32, rec: &mut Rec) -> R<Option<u32>> {
        let Some(at) = (id.wrapping_sub(self.first) as usize).checked_sub(self.strings.len()) else { return Ok(None) };
        let (Some(&pos), Some(block)) = (self.nodes.get(at), &self.block) else { return bad("bitcode: invalid metadata id") };
        Cursor::new(data, pos).record(block, rec)
    }
    pub fn string<'d>(&self, data: &'d [u8], id: u32) -> Option<&'d [u8]> {
        let &(at, len) = self.strings.get(id.wrapping_sub(self.first) as usize)?;
        Some(&data[at as usize..(at + len) as usize])
    }
    #[inline]
    pub fn is_string(&self, id: u32) -> bool {
        (id.wrapping_sub(self.first) as usize) < self.strings.len()
    }
}

/// What the reader does with an attachment.
#[derive(Copy, Clone, PartialEq, Debug)]
pub enum Kind {
    Ignored,
    Tbaa,
    Prof,
    Scope,
    NoAlias,
    Invariant,
    NonTemporal,
    /// Of a function: its subprogram.
    Dbg,
}

/// Kinds by the number the file gives them.
pub fn read_kinds(cur: &mut Cursor, sub: Sub, info: &BlockInfo, kinds: &mut Vec<Kind>) -> R<()> {
    crate::table::records(cur, sub, info, &mut Rec::default(), |code, r| {
        if code == 6 && r.at(0) < 1 << 16 {
            let i = r.at(0) as usize;
            let name: Vec<u8> = r.iter().skip(1).map(|&c| c as u8).collect();
            kinds.resize(kinds.len().max(i + 1), Kind::Ignored);
            kinds[i] = match &name[..] {
                b"tbaa" => Kind::Tbaa,
                b"prof" => Kind::Prof,
                b"alias.scope" => Kind::Scope,
                b"noalias" => Kind::NoAlias,
                b"invariant.load" => Kind::Invariant,
                b"nontemporal" => Kind::NonTemporal,
                b"dbg" => Kind::Dbg,
                _ => Kind::Ignored,
            };
        }
        Ok(())
    })
}
