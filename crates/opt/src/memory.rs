//! Memory versions: each instruction that can write makes one, each block where several meet has its own (as LLVM's
//! MemorySSA). A walk up the chain finds what a load really depends on.
use crate::alias::{Alias, Loc, ModRef, Rel, UNKNOWN};
use zeus_ir::*;

/// A version: a value (the instruction that made it), a block (where versions meet), or the memory at the entry.
#[derive(Copy, Clone, PartialEq, Eq, Hash, Debug)]
pub struct Version(pub u32);

const MEET: u32 = 1 << 31;

impl Version {
    pub const ENTRY: Version = Version(u32::MAX);
    pub const UNSET: Version = Version(u32::MAX - 1);
    pub fn meet(b: Block) -> Version {
        Version(b.0 | MEET)
    }
    #[inline]
    pub fn as_def(self) -> Option<Val> {
        (self.0 & MEET == 0).then_some(Val(self.0))
    }
    #[inline]
    pub fn as_meet(self) -> Option<Block> {
        (self.0 & MEET != 0 && self.0 < Version::UNSET.0).then_some(Block(self.0 & !MEET))
    }
}

#[derive(Default)]
pub struct Memory {
    /// For an instruction that writes: the version before it. For a load, once visited: the version it depends on.
    pub before: Vec<Version>,
    pub block_in: Vec<Version>,
    pub block_out: Vec<Version>,
    /// Meets that turned out to be trivial, by block.
    same: Vec<Version>,
    seen: Vec<u32>,
    stamp: u32,
    stack: Vec<Version>,
}

/// Does this instruction make a new version?
pub fn writes(ctx: &Ctx, f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::Store | Op::MemCpy | Op::MemMove | Op::MemSet | Op::Fence | Op::CmpXchg | Op::AtomicRmw | Op::VaArg => true,
        Op::Load => i.mem().order > Order::Monotonic,
        Op::Call | Op::Invoke => !crate::alias::call_attrs(ctx, f, v).any(FnAttr::READNONE | FnAttr::READONLY),
        Op::Asm => !i.call_attrs().any(FnAttr::READNONE | FnAttr::READONLY),
        Op::Intrin => {
            use Intrinsic::*;
            let n = Intrinsic::from(i.sub);
            n.effect() == Effect::Effect
                && !matches!(
                    n,
                    Assume | Prefetch | NoAliasScope | StackSave | ReadCycleCounter | X86Rdtsc | X86Pause | X86Vzeroupper | Trap
                        | UbsanTrap
                )
        }
        _ => false,
    }
}

impl Memory {
    pub fn compute(&mut self, ctx: &Ctx, f: &Func, cfg: &Cfg) {
        let (n, nb) = (f.insts.len(), f.blocks.len());
        for (v, len) in [(&mut self.before, n), (&mut self.block_in, nb), (&mut self.block_out, nb), (&mut self.same, nb)] {
            v.clear();
            v.resize(len, Version::UNSET);
        }
        self.seen.clear();
        self.seen.resize(nb, 0);
        self.stamp = 0;
        for (k, &b) in cfg.rpo.iter().enumerate() {
            let mut cur = Version::UNSET;
            if k == 0 {
                cur = Version::ENTRY;
            }
            for &p in cfg.preds(b) {
                let o = self.block_out[p.ix()];
                if cur == Version::UNSET && o != Version::UNSET {
                    cur = o;
                } else if cur != o {
                    cur = Version::meet(b);
                    break;
                }
            }
            self.block_in[b.ix()] = cur;
            let mut v = f.first(b);
            while v.is_some() {
                if !f.op(v).is_pure() && writes(ctx, f, v) {
                    self.before[v.ix()] = cur;
                    cur = Version(v.0);
                }
                v = f.next(v);
            }
            self.block_out[b.ix()] = cur;
        }
        // Loops that write nothing: the version is the same all along. Inner ones first.
        for &b in cfg.rpo.iter().rev() {
            if self.block_in[b.ix()] != Version::meet(b) {
                continue;
            }
            let mut only = Version::UNSET;
            for &p in cfg.preds(b) {
                let o = self.resolve(self.block_out[p.ix()]);
                if o == Version::meet(b) || o == only {
                    continue;
                }
                if only != Version::UNSET {
                    only = Version::meet(b);
                    break;
                }
                only = o;
            }
            if only != Version::meet(b) && only != Version::UNSET {
                self.same[b.ix()] = only;
            }
        }
    }

    #[inline]
    pub fn resolve(&self, mut v: Version) -> Version {
        while let Some(b) = v.as_meet() {
            let s = self.same[b.ix()];
            if s == Version::UNSET {
                break;
            }
            v = s;
        }
        v
    }

    /// Takes a removed instruction out of the chain: call it before the version is used again. `before` stays, as a link.
    pub fn grow(&mut self, f: &Func) {
        self.before.resize(f.insts.len(), Version::UNSET);
    }
}

/// What the walks need to look at.
#[derive(Copy, Clone)]
pub struct View<'a> {
    pub ctx: &'a Ctx,
    pub f: &'a Func,
    pub cfg: &'a Cfg,
    pub dom: &'a Dom,
    pub alias: &'a Alias,
}

/// Is `v` the same during all the runs of the code between the immediate dominator of `b` and `b`?
fn outside(w: &View, v: u32, b: Block) -> bool {
    if v >> 31 != 0 {
        // A global, or no value.
        return true;
    }
    let v = Val(v);
    let d = w.f.block_of(v);
    // A value replaced since is nowhere: no idea.
    w.f.op(v).is_global() || !d.is_none() && d != b && w.dom.dominates(d, b)
}

impl Memory {
    /// The version `l` depends on: the last instruction that can write it, going up from `from`; or the meeting of paths
    /// where that depends on the path. `steps` limits the work.
    pub fn clobber(&mut self, w: View, l: &Loc, from: Version, steps: &mut u32) -> Version {
        let mut v = self.resolve(from);
        loop {
            if *steps == 0 {
                return v;
            }
            *steps -= 1;
            if v == Version::ENTRY {
                return v;
            }
            if let Some(d) = v.as_def() {
                if w.f.op(d) != Op::Nop && w.alias.mod_ref(w.ctx, w.f, d, l, true).writes {
                    return v;
                }
                v = self.resolve(self.before[d.ix()]);
                continue;
            }
            let b = v.as_meet().unwrap();
            let above = self.resolve(self.block_out[w.dom.idom[b.ix()].ix()]);
            if above == v || !self.clean_between(w, l, b, above, steps) {
                return v;
            }
            v = above;
        }
    }

    /// Does nothing write `l` on the paths from the immediate dominator of `b` (whose last version is `above`) to `b`?
    fn clean_between(&mut self, w: View, l: &Loc, b: Block, above: Version, steps: &mut u32) -> bool {
        let exact = outside(&w, l.addr.base, b) && outside(&w, l.addr.idx, b);
        self.stamp += 1;
        self.seen[b.ix()] = self.stamp;
        self.stack.clear();
        for &p in w.cfg.preds(b) {
            self.stack.push(self.block_out[p.ix()]);
        }
        while let Some(v) = self.stack.pop() {
            let mut v = self.resolve(v);
            loop {
                if v == above {
                    break;
                }
                if v == Version::ENTRY || v == Version::UNSET || *steps == 0 {
                    return false;
                }
                *steps -= 1;
                if let Some(d) = v.as_def() {
                    if w.f.op(d) != Op::Nop && w.alias.mod_ref(w.ctx, w.f, d, l, exact).writes {
                        return false;
                    }
                    v = self.resolve(self.before[d.ix()]);
                    continue;
                }
                let m = v.as_meet().unwrap();
                if self.seen[m.ix()] != self.stamp {
                    self.seen[m.ix()] = self.stamp;
                    for &p in w.cfg.preds(m) {
                        self.stack.push(self.block_out[p.ix()]);
                    }
                }
                break;
            }
        }
        true
    }
}

/// How the bytes of `l` were set by the instruction `d` that writes them.
#[derive(Copy, Clone, Debug, PartialEq)]
pub enum Source {
    /// By this store, starting that many bytes after its first one.
    Store(Val, u32),
    /// All bytes equal to this i8 value.
    Byte(Val),
    /// Copied from that address.
    Copy { ptr: Val, off: i64 },
    /// Undefined content.
    Undef,
    Zero,
}

pub fn source(w: View, libs: &crate::libc::Libs, d: Val, l: &Loc) -> Option<Source> {
    let i = w.f.inst(d);
    if i.flags.has(Fl::VOLATILE) && matches!(i.op, Op::Store | Op::MemCpy | Op::MemMove | Op::MemSet) || l.size == UNKNOWN {
        return None;
    }
    let inside = |to: &Loc| match w.alias.relate(w.ctx, w.f, to, l, true) {
        Rel::At(o) if o >= 0 && to.size != UNKNOWN && o as u64 + l.size <= to.size => Some(o),
        _ => None,
    };
    match i.op {
        Op::Store if i.mem().order <= Order::Unordered => {
            let t = w.f.ty(i.va());
            // The bits of an i1 or an i7 do not fill their bytes.
            if t.is_agg() || t.bits() % 8 != 0 && t.is_vec() {
                return None;
            }
            inside(&w.alias.loc(w.f, d)).map(|o| Source::Store(d, o as u32))
        }
        Op::MemSet => {
            let n = w.f.as_iconst(i.vc())?;
            inside(&w.alias.at(w.f, i.va(), n, d)).map(|_| Source::Byte(i.vb()))
        }
        Op::MemCpy | Op::MemMove => {
            let n = w.f.as_iconst(i.vc())?;
            inside(&w.alias.at(w.f, i.va(), n, d)).map(|off| Source::Copy { ptr: i.vb(), off })
        }
        Op::Call | Op::Invoke if l.addr.root == d.0 => match libs.of_call(w.ctx, w.f, d)? {
            crate::libc::Lib::Calloc | crate::libc::Lib::RustAllocZeroed => Some(Source::Zero),
            crate::libc::Lib::Malloc | crate::libc::Lib::New | crate::libc::Lib::NewArray | crate::libc::Lib::RustAlloc
            | crate::libc::Lib::AlignedAlloc => Some(Source::Undef),
            _ => None,
        },
        Op::Intrin if matches!(Intrinsic::from(i.sub), Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd) => {
            let p = *w.f.args(d).last()?;
            (w.alias.of(w.f, p).root == l.addr.root).then_some(Source::Undef)
        }
        _ => None,
    }
}

/// `true` when nothing between two versions can read `l`... used by the removal of stores.
pub fn reads(w: View, v: Val, l: &Loc) -> bool {
    w.alias.mod_ref(w.ctx, w.f, v, l, true) != ModRef::NONE && w.alias.mod_ref(w.ctx, w.f, v, l, true).reads
}
