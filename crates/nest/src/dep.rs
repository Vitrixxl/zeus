//! Memory accesses of one loop: how they move along it, and how many iterations can run side by side.
use crate::lift::{Kind, Nest, R};
use crate::mem::Mem;
use crate::poly::{Atom, Poly, Polys};
use zeus_ir::{Ctx, Func, Op, Val};

#[derive(Clone, Debug)]
pub struct Acc {
    pub node: u32,
    pub write: bool,
    pub size: i64,
    /// Bytes from one iteration to the next. None: irregular.
    pub coef: Option<Poly>,
    /// Address at iteration 0 (the whole address when irregular).
    pub rest: Poly,
    pub src: Val,
    /// Pointer operand of the instruction.
    pub ptr: Val,
    /// Order in the body.
    pub at: u32,
    pub pred: R,
}

#[derive(Clone, Debug, PartialEq)]
pub enum Pair {
    /// Never in the way.
    Free,
    /// Fine as long as fewer iterations than that run together.
    Under(i64),
    /// Fine if the memory they cover is found apart at run time.
    Check,
    No,
}

/// Does this polynomial change in loop `l` of the nest by something else than its counter?
pub fn varies_otherwise(nest: &Nest, polys: &Polys, p: &Poly, l: u32) -> bool {
    p.terms.iter().any(|(m, _)| {
        m.iter().filter(|&&a| a != 0).any(|&a| match polys.kind(a) {
            Atom::Sym(_) => false,
            Atom::Iv(_) => false,
            Atom::Val(v, _) => nest.node_of.get(&v).and_then(|&r| nest.node(r)).is_some_and(|n| n.vary >> l & 1 != 0),
        })
    })
}

pub fn accesses(f: &Func, nest: &Nest, polys: &Polys, l: u32, nodes: &[u32]) -> Vec<Acc> {
    let atom = nest.loops[l as usize].atom;
    let mut out = Vec::new();
    for (at, &id) in nodes.iter().enumerate() {
        let n = &nest.nodes[id as usize];
        if !matches!(n.kind, Kind::Load | Kind::Store) {
            continue;
        }
        let p = nest.poly(n);
        let i = f.inst(n.src);
        let ptr = if i.op == Op::Load { i.va() } else { i.vb() };
        let (coef, rest) = match p.split(atom) {
            Some((c, r)) if !varies_otherwise(nest, polys, p, l) => (Some(c), r),
            _ => (None, p.clone()),
        };
        out.push(Acc {
            node: id,
            write: n.kind == Kind::Store,
            size: n.ty.store_bytes() as i64,
            coef,
            rest,
            src: n.src,
            ptr,
            at: at as u32,
            pred: n.pred,
        });
    }
    out
}

/// Two accesses of one loop, `a` before `b` in the body (or the same one). All the lanes of an operation run before the next
/// operation: what goes wrong is `b` at iteration y meeting `a` at a later iteration x of the same group.
///
/// A store never bothers itself: its lanes are written in order when they are not side by side.
pub fn pair(ctx: &Ctx, f: &Func, mem: &mut Mem, scoped: bool, a: &Acc, b: &Acc) -> Pair {
    if a.node == b.node {
        return Pair::Free;
    }
    let related = match (&a.coef, &b.coef) {
        (Some(ca), Some(cb)) => a.rest.distance(&b.rest).map(|d| (ca, cb, d)),
        _ => None,
    };
    if let Some((ca, cb, d)) = related {
        if ca == cb {
            if let Some(c) = ca.as_const() {
                if c == 0 {
                    // One place for all iterations.
                    let apart = d >= b.size || -d >= a.size;
                    return if apart { Pair::Free } else { Pair::Under(1) };
                }
                // a at x, b at y = x - delta: c * delta + d in (-a.size, b.size).
                return match first_hit(c, d, a.size, b.size) {
                    Some(k) => Pair::Under(k),
                    None => Pair::Free,
                };
            }
            // A stride only known at run time.
            return Pair::Check;
        }
        // Same array walked at two speeds.
        return Pair::No;
    }
    if mem.distinct(ctx, f, a.ptr, b.ptr) || !may_overlap(ctx, f, scoped, a.src, b.src) {
        return Pair::Free;
    }
    if a.coef.is_some() && b.coef.is_some() { Pair::Check } else { Pair::No }
}
/// What the front end told. Alias scopes declared inside the loop only hold within one iteration.
pub fn may_overlap(ctx: &Ctx, f: &Func, scoped: bool, a: Val, b: Val) -> bool {
    if !scoped {
        return f.alias_info_may_overlap(ctx, a, b);
    }
    let tag = |v: Val| f.inst(v).c.checked_sub(1).map_or(0, |i| f.alias[i as usize].tbaa);
    ctx.tbaa_may_alias(tag(a), tag(b))
}

/// Smallest `k >= 1` with `c * k + d` in `(-below, above)`.
pub fn first_hit(c: i64, d: i64, below: i64, above: i64) -> Option<i64> {
    let (c, d, below, above) = (c as i128, d as i128, below as i128, above as i128);
    // Mirror so that c > 0.
    let (c, d, below, above) = if c < 0 { (-c, -d, above, below) } else { (c, d, below, above) };
    // c * k + d > -below
    let k = ((-below - d).div_euclid(c) + 1).max(1);
    (c * k + d < above).then_some(k.min(i64::MAX as i128) as i64)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn hits() {
        // a[i+1] = a[i]: the store (a) at x and the load (b) at y = x + 1: load first in the body, so a = load, d = -4.
        // load[x] vs store[y], y = x - k: 4k - 4 = 0 at k = 1.
        assert_eq!(first_hit(4, -4, 4, 4), Some(1));
        assert_eq!(first_hit(4, -32, 4, 4), Some(8));
        assert_eq!(first_hit(4, 4, 4, 4), None);
        assert_eq!(first_hit(-4, 16, 4, 4), Some(4));
        // Two fields of a structure.
        assert_eq!(first_hit(8, 4, 4, 4), None);
        assert_eq!(first_hit(8, -4, 4, 4), None);
        // Brute force.
        for c in [-7i64, -4, -1, 1, 3, 8] {
            for d in -40i64..40 {
                for (b, a) in [(4, 4), (1, 8), (8, 1)] {
                    let want = (1..200).find(|k| c * k + d > -b && c * k + d < a);
                    assert_eq!(first_hit(c, d, b, a), want, "{c} {d} {b} {a}");
                }
            }
        }
    }
}
