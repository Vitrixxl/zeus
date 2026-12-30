//! Keeps one copy of functions that do the same thing (templates, generics). Twice: before inlining, those that are the same to the last detail; at the very end,
//! those that only differ in what is known of their addresses, which would have been lost for the callers too.
use crate::calls::CallGraph;
use crate::{Options, globals, par};
use zeus_ir::util::{Map, mix};
use zeus_ir::*;

/// Numbers values in the order they are met, so that two bodies can be compared.
#[derive(Default)]
struct Scratch {
    number: Vec<u32>,
    order: Vec<Val>,
}

impl Scratch {
    /// A hash of all that [`same`] compares.
    fn hash(&mut self, f: &Func) -> u64 {
        self.number.clear();
        self.number.resize(f.insts.len(), u32::MAX);
        let mut n = 0;
        for i in 0..f.nparams {
            self.number[i as usize] = i;
            n += 1;
        }
        for &b in &f.layout {
            for v in f.block_insts(b) {
                self.number[v.ix()] = n;
                n += 1;
            }
        }
        let mut h = mix(f.sig.0 as u64, f.layout.len() as u64);
        h = mix(h, f.attrs.0 as u64);
        for &b in &f.layout {
            for v in f.block_insts(b) {
                let i = f.inst(v);
                h = mix(h, i.op as u64 | (i.sub as u64) << 8 | (i.flags.0 as u64) << 24 | (i.ty.0 as u64) << 32);
                f.each_operand(v, |o| h = mix(h, if self.number[o.ix()] != u32::MAX { self.number[o.ix()] as u64 } else { constant(f, o) }));
            }
        }
        h ^ h >> 32
    }
}

fn constant(f: &Func, v: Val) -> u64 {
    let i = f.inst(v);
    match i.op {
        // Two functions that call themselves are the same when each calls itself.
        Op::SymAddr if i.a == f.sym.0 => 1,
        Op::IConst | Op::FConst | Op::SymAddr | Op::Zero | Op::Undef | Op::Poison => {
            mix(mix(i.op as u64 | (i.ty.0 as u64) << 8, i.a as u64 | (i.b as u64) << 32), i.c as u64)
        }
        _ => i.op as u64,
    }
}

fn same_constant(f: &Func, a: Val, g: &Func, b: Val) -> bool {
    let (i, j) = (f.inst(a), g.inst(b));
    if i.op != j.op || i.ty != j.ty {
        return false;
    }
    match i.op {
        Op::SymAddr if i.a == f.sym.0 && j.a == g.sym.0 => (i.b, i.c) == (j.b, j.c),
        Op::IConst | Op::FConst | Op::SymAddr | Op::Zero | Op::Undef | Op::Poison => (i.a, i.b, i.c) == (j.a, j.b, j.c),
        Op::WConst => f.const_bytes(a) == g.const_bytes(b),
        Op::AggConst => {
            let (x, y) = (f.extra_vals(i.a, i.b), g.extra_vals(j.a, j.b));
            x.len() == y.len() && x.iter().zip(y).all(|(&a, &b)| same_constant(f, a, g, b))
        }
        _ => false,
    }
}

/// Do two functions do the same thing? `apart` gets the accesses of `f` whose alias information differs.
fn same(f: &Func, g: &Func, apart: &mut Vec<Val>, s: &mut Scratch) -> bool {
    if f.sig != g.sig
        || f.attrs != g.attrs
        || f.personality != g.personality
        || f.layout.len() != g.layout.len()
        || f.nscopes != g.nscopes
        || !f.addr_taken.is_empty()
        || !g.addr_taken.is_empty()
    {
        return false;
    }
    // From the values of `f` to those of `g`.
    s.order.clear();
    s.order.resize(f.insts.len(), Val::NONE);
    (0..f.nparams).for_each(|i| s.order[i as usize] = Val(i));
    let mut blocks = vec![Block::NONE; f.blocks.len()];
    for (&b, &c) in f.layout.iter().zip(&g.layout) {
        blocks[b.ix()] = c;
        let (mut v, mut w) = (f.first(b), g.first(c));
        while v.is_some() && w.is_some() {
            s.order[v.ix()] = w;
            (v, w) = (f.next(v), g.next(w));
        }
        if v.is_some() || w.is_some() {
            return false;
        }
    }
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let w = s.order[v.ix()];
            let (i, j) = (*f.inst(v), *g.inst(w));
            if (i.op, i.flags, i.sub, i.ty) != (j.op, j.flags, j.sub, j.ty) {
                return false;
            }
            let mut mine = [Val::NONE; 4];
            let mut long: Vec<Val> = Vec::new();
            let mut n = 0;
            f.each_operand(v, |o| {
                if n < 4 { mine[n] = o } else { long.push(o) }
                n += 1;
            });
            let (mut k, mut ok) = (0, true);
            g.each_operand(w, |o| {
                let m = if k < 4 { mine[k] } else { long.get(k - 4).copied().unwrap_or(Val::NONE) };
                k += 1;
                ok &= m.is_some() && if s.order[m.ix()].is_some() { s.order[m.ix()] == o } else { same_constant(f, m, g, o) };
            });
            if !ok || k != n {
                return false;
            }
            // Fields that are not values.
            let fields = match i.op {
                Op::Alloca => i.a == j.a,
                Op::Gep | Op::InsertValue | Op::Call | Op::Invoke | Op::AtomicRmw => i.c == j.c,
                Op::ExtractValue => i.b == j.b,
                Op::Shuffle => {
                    let n = i.ty.lanes() as usize;
                    f.extra[i.c as usize..][..n] == g.extra[j.c as usize..][..n]
                }
                Op::Asm => f.asms[i.c as usize] == g.asms[j.c as usize],
                Op::Phi => f.phi_pairs(v).zip(g.phi_pairs(w)).all(|(x, y)| blocks[x.1.ix()] == y.1),
                Op::LandingPad => {
                    let kind = |f: &Func, i: &Inst| -> Vec<u32> { (0..i.b).map(|k| f.extra[(i.a + 2 * k) as usize]).collect() };
                    kind(f, &i) == kind(g, &j)
                }
                Op::Switch => f.switch_cases(v).map(|c| c.0).eq(g.switch_cases(w).map(|c| c.0)),
                _ => true,
            };
            if !fields {
                return false;
            }
            if i.op.is_term() {
                let (mut a, mut b) = (Vec::new(), Vec::new());
                f.each_succ(v, |s| a.push(blocks[s.ix()]));
                g.each_succ(w, |s| b.push(s));
                if a != b {
                    return false;
                }
            }
            if matches!(i.op, Op::Load | Op::Store) {
                let info = |f: &Func, c: u32| if c == 0 { Alias::default() } else { f.alias[c as usize - 1] };
                if info(f, i.c) != info(g, j.c) {
                    apart.push(v);
                }
            }
        }
    }
    true
}

/// True if some function went away. `last`: what is known of addresses has served.
pub fn run(m: &mut Module, opts: &Options, last: bool) -> bool {
    // Bodies are only read when their outlines are the same.
    let outline = |f: &Func| {
        let ends = [f.layout[0], f.layout[f.layout.len() - 1]].map(|b| f.block_insts(b).count() as u64);
        mix(mix(f.sig.0 as u64, f.layout.len() as u64), mix(f.attrs.0 as u64, ends[0] << 32 | ends[1]))
    };
    let mut alike: Map<u64, u32> = Map::default();
    m.funcs.iter().for_each(|f| *alike.entry(outline(f)).or_default() += 1);
    let hashes = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, s: &mut Scratch| {
        if alike[&outline(f)] > 1 { s.hash(f) } else { mix(k as u64, 1) }
    });
    let mut known: Map<u64, Vec<u32>> = Map::default();
    if !hashes.iter().any(|&h| std::mem::replace(known.entry(h).or_default(), vec![0]).len() == 1) {
        return false;
    }
    known.clear();
    let cg = CallGraph::new(m, opts.threads);
    let mut to: Vec<Sym> = (0..m.ctx.syms.len() as u32).map(Sym).collect();
    let mut scratch = Scratch::default();
    let mut any = false;
    // Is the address used for anything but calls? Visible symbols are in `escapes`, so look at the references too.
    let mut addressed = vec![false; m.funcs.len()];
    cg.refs.iter().flatten().for_each(|&f| addressed[f as usize] = true);
    for r in &m.ctx.relocs {
        if let SymKind::Func { body: Some(b), .. } = m.ctx.sym(r.sym).kind {
            addressed[b as usize] = true;
        }
    }
    for k in 0..m.funcs.len() {
        let s = m.ctx.sym(m.funcs[k].sym);
        if s.linkage.is_interposable() || s.linkage == Linkage::AvailableExternally || s.prefix.len != 0 || s.section.len != 0 {
            continue;
        }
        let same_hash = known.entry(hashes[k]).or_default();
        let mut found = None;
        for &o in same_hash.iter() {
            let t = m.ctx.sym(m.funcs[o as usize].sym);
            if t.feat != s.feat {
                continue;
            }
            let mut apart = Vec::new();
            if same(&m.funcs[o as usize], &m.funcs[k], &mut apart, &mut scratch) && (last || apart.is_empty()) {
                found = Some((o, apart));
                break;
            }
        }
        let Some((o, apart)) = found else {
            same_hash.push(k as u32);
            continue;
        };
        let (mine, other) = (m.funcs[k].sym, m.funcs[o as usize].sym);
        let free = |s: &Symbol, k: usize| s.unnamed_addr || s.linkage.is_local() && !addressed[k];
        let t = m.ctx.sym(other);
        // One of the two addresses changes: that one must not matter.
        if !free(s, k) && !(free(t, o as usize) && s.linkage.is_local()) || s.used {
            continue;
        }
        for v in apart {
            m.funcs[o as usize].inst_mut(v).c = 0;
        }
        if s.linkage.is_local() {
            to[mine.0 as usize] = other;
            m.ctx.syms[other.0 as usize].unnamed_addr &= free(m.ctx.sym(mine), k);
            any = true;
        } else if s.linkage == Linkage::External && s.comdat == 0 && t.comdat == 0 && t.linkage.is_local() | (t.linkage == Linkage::External) {
            // Seen from outside: a second name for the same code.
            m.ctx.syms[mine.0 as usize].kind = SymKind::Alias { target: other, offset: 0 };
            any = true;
        }
    }
    if any {
        globals::rename(m, &to, opts.threads);
        for k in 0..to.len() {
            if to[k].0 != k as u32 {
                crate::dead::undefine(&mut m.ctx.syms[k]);
            }
        }
        crate::dead::sweep(m);
    }
    any
}
