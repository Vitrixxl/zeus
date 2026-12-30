//! Where the code of a function comes from, for programs compiled with `-g`: files, lines, columns and functions. Neither variables nor types.
//!
//! [`crate::Func::debug`] is `None` without `-g`, and no pass looks at it to decide anything: the code must be the same. What copies or
//! renumbers values takes the places along; a value made by a pass has none, and code generation gives it the place of what comes before.
use crate::{Func, Op, Val};
use std::sync::Arc;

#[derive(Debug, PartialEq, Eq, Hash, Default)]
pub struct SrcFile {
    pub dir: Box<[u8]>,
    pub name: Box<[u8]>,
}

/// What was compiled at once: a file of C, a crate.
#[derive(Debug, PartialEq, Eq, Hash)]
pub struct SrcUnit {
    pub file: Arc<SrcFile>,
    /// `DW_LANG_*`
    pub language: u16,
}

/// A function of the source.
#[derive(Debug, PartialEq, Eq, Hash)]
pub struct SrcFunc {
    pub name: Box<[u8]>,
    /// Its symbol, when that is another name.
    pub linkage: Box<[u8]>,
    pub file: Arc<SrcFile>,
    pub line: u32,
    pub unit: Arc<SrcUnit>,
}

#[derive(Copy, Clone, Debug, PartialEq, Eq, Hash, Default)]
pub struct Place {
    pub line: u32,
    pub column: u16,
    /// In [`Debug::files`].
    pub file: u16,
    /// In [`Debug::scopes`].
    pub scope: u32,
}

/// The function itself, or one that was copied into it.
#[derive(Clone, Debug)]
pub struct Scope {
    pub func: Arc<SrcFunc>,
    /// Where it was called: 1 + an index in [`Debug::places`]. 0 for the function itself, or when nobody knows.
    pub call: u32,
}

#[derive(Clone, Debug)]
pub struct Debug {
    /// By value: 0, or 1 + an index in `places`. Shorter than the values when passes added some.
    of: Vec<u32>,
    pub places: Vec<Place>,
    /// The first one is the function itself.
    pub scopes: Vec<Scope>,
    pub files: Vec<Arc<SrcFile>>,
}

impl Debug {
    pub fn new(places: Vec<Place>, scopes: Vec<Scope>, files: Vec<Arc<SrcFile>>, of: Vec<u32>) -> Debug {
        Debug { of, places, scopes, files }
    }
    /// 0, or 1 + an index in `places`.
    #[inline]
    pub fn at(&self, v: Val) -> u32 {
        self.of.get(v.ix()).copied().unwrap_or(0)
    }
    pub fn set(&mut self, v: Val, place: u32) {
        if self.of.len() <= v.ix() {
            if place == 0 {
                return;
            }
            self.of.resize(v.ix() + 1, 0);
        }
        self.of[v.ix()] = place;
    }
    /// The same places for values with other numbers: `new` gives that of each old one, or `None`.
    pub fn renumbered(&self, new: impl Fn(Val) -> Option<Val>) -> Debug {
        let mut d = Debug { of: Vec::with_capacity(self.of.len()), places: self.places.clone(), scopes: self.scopes.clone(), files: self.files.clone() };
        d.take_from(self, 0, new);
        d
    }
    fn take_from(&mut self, g: &Debug, shift: u32, new: impl Fn(Val) -> Option<Val>) {
        for (v, &p) in g.of.iter().enumerate().filter(|x| *x.1 != 0) {
            if let Some(to) = new(Val(v as u32)) {
                self.set(to, p + shift);
            }
        }
    }
    /// `g` was copied here, at a call whose place is `call`.
    pub fn inlined(&mut self, g: &Debug, call: u32, new: impl Fn(Val) -> Option<Val>) {
        let (places, scopes) = (self.places.len() as u32, self.scopes.len() as u32);
        let files: Vec<u16> = g
            .files
            .iter()
            .map(|f| {
                let at = self.files.iter().position(|x| Arc::ptr_eq(x, f) || x == f).unwrap_or_else(|| {
                    self.files.push(f.clone());
                    self.files.len() - 1
                });
                // More files than that in one function: the wrong name, for want of better.
                at.min(u16::MAX as usize) as u16
            })
            .collect();
        self.scopes.extend(g.scopes.iter().map(|s| Scope { func: s.func.clone(), call: if s.call == 0 { call } else { s.call + places } }));
        self.places.extend(g.places.iter().map(|p| Place { file: files[p.file as usize], scope: p.scope + scopes, ..*p }));
        self.take_from(g, places, new);
    }
}

impl Func {
    /// `to` was made from `from`.
    #[inline]
    pub fn same_place(&mut self, from: Val, to: Val) {
        if let Some(d) = &mut self.debug {
            let p = d.at(from);
            d.set(to, p);
        }
    }
    /// The next value made will be made from `from`.
    #[inline]
    pub fn next_place(&mut self, from: Val) {
        if self.debug.is_some() && from.is_some() {
            self.same_place(from, Val(self.insts.len() as u32));
        }
    }
    /// What passes made without saying where it comes from gets the place of what reads it, in the same block. For code generation.
    pub fn guess_places(&mut self) {
        let Some(mut d) = self.debug.take() else { return };
        for &b in &self.layout {
            let mut v = self.blocks[b.ix()].last;
            while v.is_some() {
                let p = d.at(v);
                if p != 0 && self.op(v) != Op::Phi {
                    self.each_operand(v, |o| {
                        if d.at(o) == 0 && self.block_of(o) == b {
                            d.set(o, p);
                        }
                    });
                }
                v = self.prev(v);
            }
        }
        self.debug = Some(d);
    }
    /// What was made since there were `count` values was made from `from`.
    #[inline]
    pub fn place_new(&mut self, count: usize, from: Val) {
        if let Some(d) = &mut self.debug {
            let p = d.at(from);
            for v in count..self.insts.len() {
                d.set(Val(v as u32), p);
            }
        }
    }
}
