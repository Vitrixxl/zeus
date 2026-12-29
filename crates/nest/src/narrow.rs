//! C computes on bytes with 32-bit integers. When only the low bits of the results are kept, narrower lanes give the same bits, and
//! more of them fit in a register.
use crate::lift::{Kind, NOR, Nest, OUT, R, outer};
use zeus_ir::util::Map;
use zeus_ir::{Fl, Func, Op, Ty};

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

pub fn run(f: &Func, nest: &mut Nest, l: u32, nodes: &[u32]) {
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
                    // Cannot happen: this many bits were asked for.
                    debug_assert!(false);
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
