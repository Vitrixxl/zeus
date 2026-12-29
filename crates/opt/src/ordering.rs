//! `match a.cmp(&b) { Less => .., Equal => .., Greater => .. }`: a jump on the three values of a comparison becomes two jumps on the comparison
//! itself. The processor compares once for both.
use zeus_ir::*;

/// True if something changed.
pub fn run(f: &mut Func) -> bool {
    let mut changed = false;
    let mut k = 0;
    while k < f.layout.len() {
        let b = f.layout[k];
        k += 1;
        let t = f.term(b);
        if t.is_none() || f.op(t) != Op::Switch {
            continue;
        }
        let i = *f.inst(t);
        let c = *f.inst(i.va());
        if c.op != Op::Intrin || c.ty.is_vec() || c.ty.bits() > 64 {
            continue;
        }
        let (less, greater) = match Intrinsic::from(c.sub) {
            Intrinsic::UCmp => (IPred::Ult, IPred::Ugt),
            Intrinsic::SCmp => (IPred::Slt, IPred::Sgt),
            _ => continue,
        };
        let args = f.args(i.va()).to_vec();
        let (x, y) = (args[0], args[1]);
        let ones = u64::MAX >> (64 - c.ty.bits());
        // Where each answer goes: less, equal, greater.
        let to = [ones, 0, 1].map(|n| f.switch_cases(t).find(|s| s.0 == n).map_or(f.switch_default(t), |s| s.1));
        let dead = |f: &Func, b: Block| f.op(f.first(b)) == Op::Unreachable;
        // What the phis of the targets receive from here.
        let mut seen: Vec<(Block, Vec<(Val, Val)>)> = Vec::new();
        let mut all: Vec<Block> = Vec::new();
        f.each_succ(t, |s| all.push(s));
        for &s in &all {
            if !seen.iter().any(|x| x.0 == s) {
                let phis: Vec<Val> = f.block_insts(s).take_while(|&v| f.op(v) == Op::Phi).collect();
                seen.push((s, phis.iter().map(|&p| (p, f.phi_from(p, b).unwrap())).collect()));
            }
        }
        for s in &seen {
            f.remove_phi_pred(s.0, b, true);
        }
        // An answer that cannot be goes with one of the others.
        let live: Vec<usize> = (0..3).filter(|&n| !dead(f, to[n])).collect();
        let test = [less, IPred::Eq, greater];
        let mut edges: Vec<(Block, Block)> = Vec::new();
        let same = |a: usize, c: usize| to[a] == to[c];
        match live[..] {
            [] | [_] => {
                let d = to[live.first().copied().unwrap_or(0)];
                *f.inst_mut(t) = Inst::br(d);
                edges.push((d, b));
            }
            [p, q] if same(p, q) => {
                *f.inst_mut(t) = Inst::br(to[p]);
                edges.push((to[p], b));
            }
            [p, q] => {
                let n = f.insert_before(t, Inst::icmp(test[p], x, y));
                *f.inst_mut(t) = Inst::cond_br(n, to[p], to[q]);
                edges.extend([(to[p], b), (to[q], b)]);
            }
            _ if same(0, 1) && same(1, 2) => {
                *f.inst_mut(t) = Inst::br(to[0]);
                edges.push((to[0], b));
            }
            _ if same(0, 1) || same(1, 2) || same(0, 2) => {
                // One answer apart from the two others.
                let one = if same(0, 1) { 2 } else if same(1, 2) { 0 } else { 1 };
                let rest = to[(one + 1) % 3];
                let n = f.insert_before(t, Inst::icmp(test[one], x, y));
                *f.inst_mut(t) = Inst::cond_br(n, to[one], rest);
                edges.extend([(to[one], b), (rest, b)]);
            }
            _ => {
                // Greater first: in a sorted table, the search goes on. Equal is seldom.
                let next = f.new_block();
                f.layout.insert(k, next);
                let n = f.insert_before(t, Inst::icmp(greater, x, y));
                *f.inst_mut(t) = Inst::cond_br(n, to[2], next);
                let e = f.push(next, Inst::icmp(IPred::Eq, x, y));
                f.push(next, Inst::cond_br(e, to[1], to[0]));
                edges.extend([(to[2], b), (to[1], next), (to[0], next)]);
                k += 1;
            }
        }
        for (d, from) in edges {
            let phis = &seen.iter().find(|s| s.0 == d).unwrap().1;
            for &(p, v) in phis {
                let mut pairs: Vec<(Val, Block)> = f.phi_pairs(p).collect();
                pairs.push((v, from));
                let ty = f.ty(p);
                let new = f.phi(ty, &pairs);
                let i = f.inst_mut(p);
                (i.a, i.b) = (new.a, new.b);
            }
        }
        changed = true;
    }
    changed
}
