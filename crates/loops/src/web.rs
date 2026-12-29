//! 32-bit numbers that go around a loop without being counters of it (`if (x > 0) a[n++] = x;`) and are extended at each use as an index:
//! when all they are made of are additions that do not overflow, they live in 64 bits, and the extensions go.
use crate::an::{Analyses, Cx, NO_LOOP};
use crate::expr::Scev;
use zeus_ir::util::Map;
use zeus_ir::{Block, Ctx, Fl, Func, Inst, Op, Ty, Val};
use zeus_opt::fwd::Fwd;
use zeus_opt::simplify::emit;

/// Phis and additions of one web.
const MAX_WEB: usize = 24;
/// Webs looked at in one function.
const MAX_WEBS: usize = 200;

/// The number an extension reads, when it keeps the sign (or there is none).
fn extended(f: &Func, v: Val) -> Option<Val> {
    let i = f.inst(v);
    let ok = i.ty == Ty::I64 && (i.op == Op::SExt || i.op == Op::ZExt && i.flags.has(Fl::NNEG));
    (ok && f.ty(i.va()) == Ty::I32).then(|| i.va())
}

/// Part of a web: a phi, or an addition that is exact.
fn link(f: &Func, v: Val) -> bool {
    let i = f.inst(v);
    match i.op {
        Op::Phi => true,
        Op::Add | Op::Sub => i.flags.has(Fl::NSW),
        _ => false,
    }
}

pub fn run(ctx: &Ctx, f: &mut Func, an: &Analyses, se: &mut Scev, fwd: &mut Fwd) -> bool {
    se.start(f);
    fwd.reset();
    let depth = |b: Block| if b.is_none() { 0 } else { an.loops.depth(b) };
    // Extensions in loops, by what they extend.
    let mut starts: Vec<Val> = Vec::new();
    for &b in &an.cfg.rpo {
        if an.loops.of[b.ix()] == NO_LOOP {
            continue;
        }
        for v in f.block_insts(b) {
            if let Some(x) = extended(f, v)
                && !f.block_of(x).is_none()
                && link(f, x)
                && !starts.contains(&x)
                && starts.len() < MAX_WEBS
            {
                starts.push(x);
            }
        }
    }
    let mut changed = false;
    // What is already wide.
    let mut wide: Map<Val, Val> = Map::default();
    for x in starts {
        if wide.contains_key(&x) {
            continue;
        }
        let Some((web, leaves)) = grow(f, x) else { continue };
        // Around a loop, or it is not worth it; and what comes from elsewhere is extended out of there.
        let deep = web.iter().map(|&v| depth(f.block_of(v))).max().unwrap();
        let head = |v: Val| {
            let l = an.loops.of[f.block_of(v).ix()];
            l != NO_LOOP && an.header(l) == f.block_of(v)
        };
        let phis = || web.iter().filter(|&&v| f.op(v) == Op::Phi);
        // It moves under a condition: the two sides of a test meet inside of the loop. What follows an inner loop does not count: such numbers
        // are read by counters, which know nothing of this.
        let of = |b: Block| an.loops.of[b.ix()];
        let turns = phis().any(|&v| head(v))
            && phis().filter(|&&v| !head(v)).all(|&v| of(f.block_of(v)) != NO_LOOP && f.phi_pairs(v).all(|(_, p)| of(p) == of(f.block_of(v))))
            && phis().any(|&v| !head(v));
        let ends = leaves.iter().all(|&v| f.op(v).is_const() || depth(f.block_of(v)) < deep && f.op(v) != Op::Invoke);
        // Counters are widened by `indvars`, with all that depends on them.
        let counts = web.iter().any(|&v| {
            let b = f.block_of(v);
            f.op(v) == Op::Phi && head(v) && {
                let e = se.of(Cx { ctx, f, an }, v);
                se.affine_in(e, b).is_some()
            }
        });
        if counts || !turns || !ends || web.iter().any(|v| wide.contains_key(v)) {
            continue;
        }
        widen(ctx, f, &web, &leaves, &mut wide);
        changed = true;
    }
    if !changed {
        return false;
    }
    widen_tests(ctx, f, &wide, &depth);
    // The extensions are the wide values; everyone else reads their low half.
    let (mut read, mut gone): (Vec<Val>, Vec<Val>) = (Vec::new(), Vec::new());
    for &b in &f.layout {
        for v in f.block_insts(b) {
            if let Some(w) = extended(f, v).and_then(|x| wide.get(&x)) {
                fwd.set(v, *w);
                gone.push(v);
            } else if !(link(f, v) && wide.contains_key(&v)) {
                f.each_operand(v, |o| {
                    if link(f, o) && wide.contains_key(&o) {
                        read.push(o);
                    }
                });
            }
        }
    }
    read.sort_unstable();
    read.dedup();
    let mut links: Vec<Val> = wide.keys().copied().filter(|&x| link(f, x)).collect();
    links.sort_unstable();
    for x in links {
        if read.binary_search(&x).is_ok() {
            let w = wide[&x];
            let at = if f.op(w) == Op::Phi { f.first_non_phi(f.block_of(w)) } else { f.next(w) };
            let low = f.insert_before(at, Inst::un(Op::Trunc, Ty::I32, w).with(Fl::NSW));
            fwd.set(x, low);
        }
        gone.push(x);
    }
    fwd.apply(f);
    for v in gone {
        f.remove(v);
    }
    true
}

/// All that is connected to `x` through phis and exact additions, from the uses to what they are made of; and what is not a link.
fn grow(f: &Func, x: Val) -> Option<(Vec<Val>, Vec<Val>)> {
    let (mut web, mut leaves) = (vec![x], Vec::new());
    let mut at = 0;
    while at < web.len() {
        let mut all = true;
        f.each_operand(web[at], |o| {
            if !f.block_of(o).is_none() && link(f, o) {
                if !web.contains(&o) {
                    web.push(o);
                }
            } else if matches!(f.op(o), Op::SymAddr | Op::BlockAddr) {
                all = false;
            } else if !leaves.contains(&o) {
                leaves.push(o);
            }
        });
        if !all || web.len() > MAX_WEB || leaves.len() > MAX_WEB {
            return None;
        }
        at += 1;
    }
    Some((web, leaves))
}

/// `v`, which is no link, in 64 bits, right where it is made.
fn extend(ctx: &Ctx, f: &mut Func, v: Val) -> Val {
    match f.op(v) {
        Op::IConst => {
            let k = f.as_sconst(v).unwrap();
            f.iconst(Ty::I64, k as u64)
        }
        // Any number of 32 bits, extended: not any number of 64 bits.
        Op::Undef => f.iconst(Ty::I64, 0),
        Op::Poison => f.poison(Ty::I64),
        op => {
            let at = if f.block_of(v).is_none() {
                f.first_non_phi(f.entry())
            } else if op == Op::Phi {
                f.first_non_phi(f.block_of(v))
            } else {
                f.next(v)
            };
            emit(ctx, f, at, Inst::un(Op::SExt, Ty::I64, v))
        }
    }
}

/// Comparisons with something known before the loop, or with another wide number. Both signs extended, any order stays what it was, the
/// unsigned one included. (The vectorizers count the turns of a loop from its test.)
fn widen_tests(ctx: &Ctx, f: &mut Func, wide: &Map<Val, Val>, depth: &dyn Fn(Block) -> u32) {
    let mut tests: Vec<Val> = Vec::new();
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let i = f.inst(v);
            let hit = |o: Val| link(f, o) && wide.contains_key(&o);
            if i.op == Op::ICmp && (hit(i.va()) || hit(i.vb())) {
                tests.push(v);
            }
        }
    }
    for v in tests {
        let i = *f.inst(v);
        let ready = |f: &Func, o: Val| wide.contains_key(&o) || matches!(f.op(o), Op::IConst) || !f.op(o).is_const() && f.op(o) != Op::Invoke && depth(f.block_of(o)) < depth(f.block_of(v));
        if !ready(f, i.va()) || !ready(f, i.vb()) {
            continue;
        }
        let mut side = |o: Val| match wide.get(&o) {
            Some(&w) => w,
            None => extend(ctx, f, o),
        };
        let (a, b) = (side(i.va()), side(i.vb()));
        *f.inst_mut(v) = Inst::icmp(i.ipred(), a, b);
    }
}

fn widen(ctx: &Ctx, f: &mut Func, web: &[Val], leaves: &[Val], wide: &mut Map<Val, Val>) {
    let mut new: Map<Val, Val> = Map::default();
    for &v in leaves {
        let w = extend(ctx, f, v);
        new.insert(v, w);
    }
    // First the places, then what they hold.
    for &v in web {
        let i = *f.inst(v);
        let w = if i.op == Op::Phi { f.insert_before(v, Inst::new(Op::Phi, Ty::I64, 0, 0, 0)) } else { f.insert_before(v, Inst { ty: Ty::I64, ..i }) };
        new.insert(v, w);
    }
    for &v in web {
        let w = new[&v];
        let i = *f.inst(v);
        if i.op == Op::Phi {
            let pairs: Vec<(Val, Block)> = f.phi_pairs(v).map(|(o, b)| (new[&o], b)).collect();
            *f.inst_mut(w) = f.phi(Ty::I64, &pairs);
        } else {
            let (a, b) = (new[&i.va()], new[&i.vb()]);
            *f.inst_mut(w) = Inst::bin(i.op, Ty::I64, a, b).with(Fl::NSW);
        }
    }
    for &v in web {
        wide.insert(v, new[&v]);
    }
    // `a[n] = x; n + 1` rather than the other way round: one register does.
    for &v in web {
        let (w, b) = (new[&v], f.block_of(new[&v]));
        let last = f.op(w) != Op::Phi && web.iter().all(|&u| f.op(u) == Op::Phi || f.block_of(u) != b || u == v);
        if last && !f.block_insts(b).any(|u| u != w && { let mut hit = false; f.each_operand(u, |o| hit |= o == v && !web.contains(&u)); hit }) {
            let t = f.term(b);
            f.move_before(t, w);
        }
    }
}
