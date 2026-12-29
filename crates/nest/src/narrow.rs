//! C computes on bytes with 32-bit integers. When only the low bits of the results are kept, narrower lanes give the same bits, and
//! more of them fit in a register.
use crate::lift::{Kind, NOR, Nest, OUT, R, outer};
use zeus_ir::util::Map;
use zeus_ir::{Fl, Func, IPred, Intrinsic, Op, Ty};

/// Amount of a shift by a constant.
fn amount(f: &Func, nest: &Nest, r: R) -> Option<u32> {
    match outer(r) {
        Some(v) => f.as_iconst(v).map(|c| c.min(255) as u32),
        None => {
            let n = nest.node(r)?;
            if n.kind == Kind::Affine { nest.poly(n).as_const().map(|c| c.clamp(0, 255) as u32) } else { None }
        }
    }
}

/// Smallest and largest value of each integer node, as signed numbers.
fn ranges(f: &Func, nest: &Nest, nodes: &[u32]) -> Vec<(i128, i128)> {
    let full = |ty: Ty| {
        let b = if ty.is_int() { ty.bits().clamp(1, 64) } else { 64 };
        (-(1i128 << (b - 1)), (1i128 << (b - 1)) - 1)
    };
    let mut out: Vec<(i128, i128)> = nest.nodes.iter().map(|n| full(n.ty)).collect();
    for &id in nodes {
        let n = &nest.nodes[id as usize];
        if n.kind != Kind::Op || !n.ty.is_int() || n.ty.bits() > 64 {
            continue;
        }
        let of = |r: R| -> (i128, i128) {
            match outer(r) {
                Some(v) => f.as_sconst(v).map_or_else(|| full(f.ty(v)), |c| (c as i128, c as i128)),
                None if r == NOR => (0, 0),
                None => match nest.nodes[r as usize].kind {
                    Kind::Affine => nest.poly(&nest.nodes[r as usize]).as_const().map_or(out[r as usize], |c| (c as i128, c as i128)),
                    _ => out[r as usize],
                },
            }
        };
        let (a, b, c) = (of(n.args[0]), of(n.args[1]), of(n.args[2]));
        let fixed = (b.0 == b.1).then_some(b.0);
        let from = || outer(n.args[0]).map_or_else(|| nest.nodes[n.args[0] as usize].ty, |v| f.ty(v)).bits();
        let pow = |v: i128| (v as u128 + 1).next_power_of_two() as i128 - 1;
        let r = match n.op {
            Op::ZExt if a.0 >= 0 => a,
            Op::ZExt => (0, (1i128 << from()) - 1),
            Op::SExt | Op::Trunc | Op::Freeze => a,
            Op::Add => (a.0 + b.0, a.1 + b.1),
            Op::Sub => (a.0 - b.1, a.1 - b.0),
            Op::Mul => {
                let p = [a.0 * b.0, a.0 * b.1, a.1 * b.0, a.1 * b.1];
                (*p.iter().min().unwrap(), *p.iter().max().unwrap())
            }
            Op::And if b.0 >= 0 || a.0 >= 0 => (0, if b.0 >= 0 && a.0 >= 0 { a.1.min(b.1) } else if b.0 >= 0 { b.1 } else { a.1 }),
            Op::Or | Op::Xor if a.0 >= 0 && b.0 >= 0 => (0, pow(a.1.max(b.1))),
            Op::LShr if a.0 >= 0 && fixed.is_some_and(|s| (0..64).contains(&s)) => (a.0 >> b.0, a.1 >> b.0),
            Op::AShr if fixed.is_some_and(|s| (0..64).contains(&s)) => (a.0 >> b.0, a.1 >> b.0),
            Op::Shl if fixed.is_some_and(|s| (0..32).contains(&s)) => (a.0 << b.0, a.1 << b.0),
            Op::UDiv | Op::SDiv if a.0 >= 0 && fixed.is_some_and(|d| d > 0) => (a.0 / b.0, a.1 / b.0),
            Op::URem | Op::SRem if a.0 >= 0 && fixed.is_some_and(|d| d > 0) => (0, a.1.min(b.0 - 1)),
            Op::Select => (b.0.min(c.0), b.1.max(c.1)),
            Op::Intrin => match Intrinsic::from(n.sub) {
                Intrinsic::SMin => (a.0.min(b.0), a.1.min(b.1)),
                Intrinsic::SMax => (a.0.max(b.0), a.1.max(b.1)),
                _ => continue,
            },
            _ => continue,
        };
        let all = full(n.ty);
        if r.0 >= all.0 && r.1 <= all.1 {
            out[id as usize] = r;
        }
    }
    out
}

/// Comparisons of widened values are done before widening, and sums cut to the limits of a type are saturating ones.
fn shorten(f: &Func, nest: &mut Nest, nodes: &[u32]) {
    let ty_of = |nest: &Nest, r: R| outer(r).map_or_else(|| nest.nodes[r as usize].ty, |v| f.ty(v));
    let konst = |nest: &Nest, r: R| match outer(r) {
        Some(v) => f.as_sconst(v),
        None if r == NOR => None,
        None => (nest.nodes[r as usize].kind == Kind::Affine).then(|| nest.poly(&nest.nodes[r as usize]).as_const()).flatten(),
    };
    let widened = |nest: &Nest, r: R| {
        let n = nest.node(r)?;
        (n.kind == Kind::Op && matches!(n.op, Op::ZExt | Op::SExt) && ty_of(nest, n.args[0]).bits() >= 8).then_some((n.op, n.args[0]))
    };
    for &id in nodes {
        let n = nest.nodes[id as usize];
        if n.kind != Kind::Op {
            continue;
        }
        if n.op == Op::ICmp {
            let p = IPred::from(n.sub);
            let Some((op, x)) = widened(nest, n.args[0]) else { continue };
            let ty = ty_of(nest, x);
            let y = match (widened(nest, n.args[1]), konst(nest, n.args[1])) {
                (Some((o, y)), _) if o == op && ty_of(nest, y) == ty => y,
                (_, Some(c)) => {
                    let (lo, hi) = if op == Op::ZExt { (0, (1i128 << ty.bits()) - 1) } else { (-(1i128 << (ty.bits() - 1)), (1i128 << (ty.bits() - 1)) - 1) };
                    if (c as i128) < lo || c as i128 > hi {
                        continue;
                    }
                    nest.constant(ty, c)
                }
                _ => continue,
            };
            // Zero-extended numbers compare as unsigned; sign-extended ones keep both orders.
            let p = match (op, p) {
                (Op::ZExt, IPred::Slt) => IPred::Ult,
                (Op::ZExt, IPred::Sle) => IPred::Ule,
                (Op::ZExt, IPred::Sgt) => IPred::Ugt,
                (Op::ZExt, IPred::Sge) => IPred::Uge,
                _ => p,
            };
            let n = &mut nest.nodes[id as usize];
            (n.args[0], n.args[1], n.sub) = (x, y, p as u16);
            continue;
        }
        // trunc(clamp(widen a + widen b, limits of the narrow type))
        if n.op != Op::Trunc || !matches!(n.ty.bits(), 8 | 16) {
            continue;
        }
        let half = 1i64 << (n.ty.bits() - 1);
        let bound = |nest: &Nest, r: R, i: Intrinsic| {
            let m = nest.node(r)?;
            if m.kind != Kind::Op || m.op != Op::Intrin || m.sub != i as u16 {
                return None;
            }
            Some((m.args[0], konst(nest, m.args[1])?))
        };
        let (x, lo, hi) = match (bound(nest, n.args[0], Intrinsic::SMin), bound(nest, n.args[0], Intrinsic::SMax)) {
            (Some((y, hi)), _) => match bound(nest, y, Intrinsic::SMax) {
                Some((x, lo)) => (x, Some(lo), hi),
                None => (y, None, hi),
            },
            (_, Some((y, lo))) => match bound(nest, y, Intrinsic::SMin) {
                Some((x, hi)) => (x, Some(lo), hi),
                None => (y, Some(lo), i64::MAX),
            },
            _ => continue,
        };
        let Some(s) = nest.node(x).copied().filter(|s| s.kind == Kind::Op && matches!(s.op, Op::Add | Op::Sub) && s.ty.bits() > n.ty.bits()) else {
            continue;
        };
        let (Some((o, a)), Some((q, b))) = (widened(nest, s.args[0]), widened(nest, s.args[1])) else { continue };
        if o != q || ty_of(nest, a) != n.ty || ty_of(nest, b) != n.ty {
            continue;
        }
        let i = match (o, s.op) {
            (Op::SExt, op) if lo == Some(-half) && hi == half - 1 => if op == Op::Add { Intrinsic::SAddSat } else { Intrinsic::SSubSat },
            // Unsigned sums only go over, differences only under.
            (Op::ZExt, Op::Add) if hi == 2 * half - 1 && lo.is_none_or(|l| l <= 0) => Intrinsic::UAddSat,
            (Op::ZExt, Op::Sub) if lo == Some(0) && hi >= 2 * half - 1 => Intrinsic::USubSat,
            _ => continue,
        };
        let n = &mut nest.nodes[id as usize];
        (n.op, n.sub, n.args, n.flags) = (Op::Intrin, i as u16, [a, b, NOR], Fl::NONE);
    }
}

pub fn run(f: &Func, nest: &mut Nest, l: u32, nodes: &[u32]) {
    shorten(f, nest, nodes);
    let is_int = |ty: Ty| ty.is_int() && matches!(ty.bits(), 16 | 32 | 64);
    if !nodes.iter().any(|&n| nest.nodes[n as usize].op == Op::Trunc) {
        return;
    }
    let n = nest.nodes.len();
    // Low bits of each result that matter.
    let mut wanted = vec![0u32; n];
    let want = |wanted: &mut Vec<u32>, nest: &Nest, r: R, bits: u32| {
        if r & OUT == 0 {
            let full = nest.nodes[r as usize].ty.bits();
            wanted[r as usize] = wanted[r as usize].max(bits.min(full));
        }
    };
    for r in &nest.loops[l as usize].recs {
        want(&mut wanted, nest, r.next, 64);
        want(&mut wanted, nest, r.node, 64);
    }
    for v in &nest.lives {
        want(&mut wanted, nest, v.node, 64);
    }
    for p in &nest.poly_nodes {
        for &r in p {
            want(&mut wanted, nest, r, 64);
        }
    }
    let range = ranges(f, nest, nodes);
    // Bits that hold every value of this, as an unsigned number.
    let holds = |r: R| -> Option<u32> {
        let (lo, hi) = match outer(r) {
            Some(v) => f.as_sconst(v).map(|c| (c as i128, c as i128))?,
            None if r == NOR => return None,
            None if nest.nodes[r as usize].kind == Kind::Affine => nest.poly(&nest.nodes[r as usize]).as_const().map(|c| (c as i128, c as i128))?,
            None => range[r as usize],
        };
        (lo >= 0).then(|| 128 - hi.leading_zeros())
    };
    let mut unsigned = vec![false; n];
    // Shifts right need more of what they work on than they give.
    let mut needs = vec![0u32; n];
    let mut movable = vec![false; n];
    for &id in nodes.iter().rev() {
        let i = id as usize;
        let node = nest.nodes[i];
        let d = wanted[i];
        if node.pred != NOR {
            want(&mut wanted, nest, node.pred, 1);
        }
        if node.kind != Kind::Op {
            if node.kind == Kind::Store {
                want(&mut wanted, nest, node.args[0], 64);
            }
            continue;
        }
        let shift = amount(f, nest, node.args[1]);
        let mut simple = is_int(node.ty);
        needs[i] = d;
        match node.op {
            Op::Add | Op::Sub | Op::Mul | Op::Or | Op::Xor if node.src.is_some() => {
                want(&mut wanted, nest, node.args[0], d);
                want(&mut wanted, nest, node.args[1], d);
                if node.op == Op::Mul {
                    needs[i] = d.max(16);
                }
            }
            Op::And if node.src.is_some() => {
                let mask = outer(node.args[1]).and_then(|v| f.as_iconst(v)).map_or(64, |c| 64 - c.leading_zeros());
                want(&mut wanted, nest, node.args[0], d.min(mask));
                want(&mut wanted, nest, node.args[1], d);
            }
            Op::Select => {
                want(&mut wanted, nest, node.args[0], 1);
                want(&mut wanted, nest, node.args[1], d);
                want(&mut wanted, nest, node.args[2], d);
            }
            Op::Shl if shift.is_some_and(|s| s < 16) => {
                want(&mut wanted, nest, node.args[0], d);
                needs[i] = d.max(16);
            }
            Op::LShr | Op::AShr if shift.is_some_and(|s| s < 16) => {
                needs[i] = (d + shift.unwrap()).max(16);
                want(&mut wanted, nest, node.args[0], d + shift.unwrap());
            }
            Op::UDiv | Op::URem | Op::SDiv | Op::SRem
                if holds(node.args[1]).is_some_and(|b| b > 0) && holds(node.args[0]).is_some() && amount(f, nest, node.args[1]).is_some() =>
            {
                // Both numbers fit: so does the result.
                let b = holds(node.args[0]).unwrap().max(holds(node.args[1]).unwrap()).max(d).max(16);
                needs[i] = b;
                want(&mut wanted, nest, node.args[0], b);
                want(&mut wanted, nest, node.args[1], b);
                unsigned[i] = true;
            }
            Op::Trunc => {
                want(&mut wanted, nest, node.args[0], d);
                simple = false;
            }
            _ => {
                simple = false;
                for a in node.args {
                    want(&mut wanted, nest, a, 64);
                }
            }
        }
        movable[i] = simple;
    }
    // Operations that feed each other share a width.
    let mut parent: Vec<u32> = (0..n as u32).collect();
    fn find(p: &mut [u32], mut x: u32) -> u32 {
        while p[x as usize] != x {
            p[x as usize] = p[p[x as usize] as usize];
            x = p[x as usize];
        }
        x
    }
    let values = |op: Op| if op == Op::Select { 1..3 } else { 0..2 };
    for &id in nodes {
        if !movable[id as usize] {
            continue;
        }
        let node = nest.nodes[id as usize];
        for k in values(node.op) {
            let a = node.args[k];
            if a & OUT == 0 && movable[a as usize] {
                let (x, y) = (find(&mut parent, id), find(&mut parent, a));
                parent[x as usize] = y;
            }
        }
    }
    let mut width = vec![0u32; n];
    for &id in nodes {
        if movable[id as usize] {
            let g = find(&mut parent, id) as usize;
            width[g] = width[g].max(needs[id as usize].max(wanted[id as usize]));
        }
    }
    // Rewrite.
    let mut forward: Map<u32, R> = Map::default();
    let mut made: Map<(R, u32), R> = Map::default();
    for &id in nodes {
        let node = nest.nodes[id as usize];
        let resolve = |r: R| forward.get(&r).copied().unwrap_or(r);
        if !movable[id as usize] {
            let mut node = node;
            for a in &mut node.args {
                if !matches!(node.kind, Kind::Rec | Kind::Out) {
                    *a = resolve(*a);
                }
            }
            if node.pred != NOR {
                node.pred = resolve(node.pred);
            }
            nest.nodes[id as usize] = node;
            if node.kind == Kind::Op && node.op == Op::Trunc && node.args[0] & OUT == 0 {
                let from = nest.nodes[node.args[0] as usize].ty.bits();
                nest.nodes[id as usize].flags = Fl::NONE;
                if from == node.ty.bits() {
                    forward.insert(id, node.args[0]);
                } else if from < node.ty.bits() {
                    // Fewer bits than it gives are looked at in the end: the others can be anything.
                    nest.nodes[id as usize].op = Op::ZExt;
                }
            }
            continue;
        }
        let bits = width[find(&mut parent, id) as usize].next_power_of_two().max(8);
        let ty = Ty::int(bits);
        let changes = bits < node.ty.bits();
        let mut args = node.args;
        for a in &mut args {
            *a = resolve(*a);
        }
        if changes {
            for k in values(node.op) {
                args[k] = cut(f, nest, args[k], ty, l, &mut made);
            }
        }
        let n = &mut nest.nodes[id as usize];
        n.args = args;
        if changes {
            n.ty = ty;
            n.flags = Fl::NONE;
            if unsigned[id as usize] {
                n.op = match n.op {
                    Op::SDiv => Op::UDiv,
                    Op::SRem => Op::URem,
                    op => op,
                };
            }
        }
    }
    for r in &mut nest.loops[l as usize].recs {
        r.next = forward.get(&r.next).copied().unwrap_or(r.next);
    }
    for v in &mut nest.lives {
        v.node = forward.get(&v.node).copied().unwrap_or(v.node);
    }
    for p in &mut nest.poly_nodes {
        for r in p {
            *r = forward.get(r).copied().unwrap_or(*r);
        }
    }
    for v in nest.node_of.values_mut() {
        *v = forward.get(v).copied().unwrap_or(*v);
    }
}

/// The low bits of `r`.
fn cut(f: &Func, nest: &mut Nest, r: R, ty: Ty, home: u32, made: &mut Map<(R, u32), R>) -> R {
    let from = outer(r).map_or_else(|| nest.nodes[r as usize].ty, |v| f.ty(v));
    if from.bits() == ty.bits() {
        return r;
    }
    if let Some(&m) = made.get(&(r, ty.bits())) {
        return m;
    }
    debug_assert!(from.bits() > ty.bits());
    let blank = |kind| crate::lift::Node {
        kind,
        op: Op::Nop,
        flags: Fl::NONE,
        sub: 0,
        ty,
        args: [NOR; 3],
        src: zeus_ir::Val::NONE,
        home,
        pred: NOR,
        vary: 0,
        poly: u32::MAX,
    };
    let new = match outer(r) {
        Some(v) if f.as_iconst(v).is_some() => {
            let id = nest.constant(ty, f.as_sconst(v).unwrap());
            made.insert((r, ty.bits()), id);
            return id;
        }
        Some(_) => crate::lift::Node { op: Op::Trunc, args: [r, NOR, NOR], ..blank(Kind::Op) },
        None => {
            let n = nest.nodes[r as usize];
            // An extension is made again, shorter.
            let source = if matches!(n.op, Op::ZExt | Op::SExt) && n.kind == Kind::Op { Some((n.op, n.args[0])) } else { None };
            match (n.kind, source) {
                (Kind::Affine, _) => crate::lift::Node { ty, src: zeus_ir::Val::NONE, ..n },
                (_, Some((op, a))) => {
                    let s = outer(a).map_or_else(|| nest.nodes[a as usize].ty, |v| f.ty(v)).bits();
                    if s == ty.bits() {
                        made.insert((r, ty.bits()), a);
                        return a;
                    }
                    crate::lift::Node { op: if s < ty.bits() { op } else { Op::Trunc }, args: [a, NOR, NOR], vary: n.vary, ..blank(Kind::Op) }
                }
                _ => crate::lift::Node { op: Op::Trunc, args: [r, NOR, NOR], vary: n.vary, ..blank(Kind::Op) },
            }
        }
    };
    nest.nodes.push(new);
    let id = nest.nodes.len() as u32 - 1;
    made.insert((r, ty.bits()), id);
    id
}
