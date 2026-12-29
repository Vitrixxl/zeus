//! Checks register allocation: runs the final code on names instead of values, and makes sure that every operand is read from a
//! place that holds it. For tests: slow, and only there when asked for.
use crate::finish::Fin;
use crate::live::{edge_args, each_def};
use crate::mir::*;
use zeus_ir::util::Set;

/// What `finish` notes while it writes: positions are numbers of final instructions.
#[derive(Copy, Clone, Debug)]
pub enum Ev {
    /// Instruction `n` of the machine IR starts here, ends here.
    Start(u32),
    End(u32),
    /// The next final instruction computes `MFunc::remat[k]`.
    Remat(u32),
    /// From here to the end of the block or to the next one: copies for this edge.
    Edge(u32),
}

/// A name: vreg, or REM + index of a remat.
const REM: u32 = 0x8000_0000;
/// Places: 0 to 31 registers, then slots by vreg.
type State = Vec<(u32, u32)>;

struct Names<'a> {
    m: &'a MFunc,
    /// (place, name) pairs.
    s: Set<(u32, u32)>,
}

fn place(r: R) -> u32 {
    if r.is_p() { r.0 } else { 32 + r.as_slot().unwrap_or(0) as u32 }
}

impl Names<'_> {
    fn holds(&self, p: u32, v: u32) -> bool {
        let rem = self.m.vregs[v as usize].remat;
        // (Made of an undefined input: any place will do.)
        self.s.contains(&(p, v)) || self.s.contains(&(u32::MAX, v)) || rem != 0 && self.s.contains(&(p, REM | (rem - 1)))
    }
    fn set(&mut self, p: u32, names: Vec<u32>) {
        self.s.retain(|x| x.0 != p);
        self.s.extend(names.into_iter().map(|n| (p, n)));
    }
    fn of(&self, p: u32) -> Vec<u32> {
        self.s.iter().filter(|x| x.0 == p).map(|x| x.1).collect()
    }
    /// `v` is defined again: nothing holds the old one.
    fn forget(&mut self, v: u32) {
        self.s.retain(|x| x.1 != v);
    }
    /// Places that hold `a` also hold `b`.
    fn alias(&mut self, a: u32, b: u32) {
        let rem = self.m.vregs[a as usize].remat;
        let same = |n: u32| n == a || rem != 0 && n == REM | (rem - 1);
        let more: Vec<(u32, u32)> = self.s.iter().filter(|x| same(x.1)).map(|x| (x.0, b)).collect();
        self.s.extend(more);
    }
    /// A copy, load or store of a slot, or exchange.
    fn step(&mut self, i: &MInst) -> bool {
        let slot = |i: &MInst| (i.base == R::SLOT && i.has(MFl::MEM)).then(|| 32 + i.disp as u32);
        match i.op {
            O::COPY => {
                let n = self.of(place(i.a));
                self.set(place(i.d), n);
            }
            O::XCHG if !i.has(MFl::MEM) => {
                let (a, b) = (self.of(place(i.a)), self.of(place(i.b)));
                self.set(place(i.a), b);
                self.set(place(i.b), a);
            }
            O::LD if slot(i).is_some() => {
                let n = self.of(slot(i).unwrap());
                self.set(place(i.d), n);
            }
            O::ST if slot(i).is_some() => {
                let n = self.of(place(i.a));
                self.set(slot(i).unwrap(), n);
            }
            o if o.is_vec() && o.shape() == Shape::V2 && i.b.is_p() && !i.has(MFl::MEM) => {
                let n = self.of(place(i.b));
                self.set(place(i.d), n);
            }
            o if o.is_vec() && o.shape() == Shape::V2 && slot(i).is_some() => {
                let n = self.of(slot(i).unwrap());
                self.set(place(i.d), n);
            }
            o if o.is_vec() && o.shape() == Shape::Store && slot(i).is_some() => {
                let n = self.of(place(i.a));
                self.set(slot(i).unwrap(), n);
            }
            _ => return false,
        }
        true
    }
}

pub fn run(m: &MFunc, f: &Fin) -> Result<(), String> {
    let n = f.blocks.len();
    let mut entry: Vec<Option<State>> = vec![None; n];
    entry[0] = Some(Vec::new());
    let mut work = vec![0usize];
    // Edges that lead to each block made for one.
    let mut made = vec![u32::MAX; n];
    for (e, &t) in f.edge_to.iter().enumerate() {
        if t as usize >= m.blocks.len() {
            made[t as usize] = e as u32;
        }
    }
    let mut rounds = 0;
    while let Some(b) = work.pop() {
        rounds += 1;
        if rounds > 40 * n + 100 {
            return Err("check: no fixed point".into());
        }
        let mut x = Names { m, s: entry[b].clone().unwrap().into_iter().collect() };
        // Taking an edge gives the names of the phis, once its copies are done.
        let phis = |x: &mut Names, e: u32| {
            let e = &m.edges[e as usize];
            let (p0, p1) = m.blocks[e.to as usize].phis;
            let ps = &m.phis[p0 as usize..p1 as usize];
            // All at once: the old names of the phis may be among the inputs.
            let mut add = Vec::new();
            for (&p, &a) in ps.iter().zip(edge_args(m, e)) {
                if a.is_none() {
                    add.push((u32::MAX, p.v() as u32));
                    continue;
                }
                for &(at, name) in &x.s {
                    let same = match a.as_remat() {
                        Some(k) => name == REM | k as u32,
                        None => {
                            let rem = m.vregs[a.v()].remat;
                            name == a.v() as u32 || rem != 0 && name == REM | (rem - 1)
                        }
                    };
                    if same {
                        add.push((at, p.v() as u32));
                    }
                }
            }
            for &p in ps {
                x.forget(p.v() as u32);
            }
            x.s.extend(add);
        };
        let bl = &f.blocks[b];
        let mut ev = f.trace.partition_point(|t| t.0 < bl.first);
        // (Events of an empty block before this one sit at the same place.)
        while ev > 0 && f.trace[ev - 1].0 == bl.first {
            ev -= 1;
        }
        let mut inside: Option<u32> = None;
        let mut remat = None;
        let mut edge = None;
        let at_block = |k: usize| f.trace_block[k] == b as u32;
        for i in bl.first..=bl.end {
            while ev < f.trace.len() && f.trace[ev].0 == i {
                if !at_block(ev) {
                    ev += 1;
                    continue;
                }
                match f.trace[ev].1 {
                    Ev::Start(n) => {
                        // The copies of the edge that led here are done.
                        if let Some(e) = edge.take() {
                            phis(&mut x, e);
                        }
                        let q = &m.insts[n as usize];
                        inside = Some(n);
                        if q.op == O::PCOPY {
                            for p in m.pairs(q).chunks_exact(2) {
                                if R(p[0]).is_v() && R(p[1]).is_p() {
                                    x.forget(R(p[0]).v() as u32);
                                    x.s.insert((p[1], R(p[0]).v() as u32));
                                }
                            }
                        }
                        if q.op == O::COPY {
                            let v = q.d;
                            if v.is_v() {
                                x.forget(v.v() as u32);
                                if q.a.is_v() {
                                    x.alias(q.a.v() as u32, v.v() as u32);
                                } else {
                                    x.s.insert((q.a.0, v.v() as u32));
                                }
                            }
                        }
                    }
                    Ev::End(n) => {
                        let q = &m.insts[n as usize];
                        if q.op == O::PCOPY {
                            for p in m.pairs(q).chunks_exact(2) {
                                let (d, a) = (R(p[0]), R(p[1]));
                                if d.is_p() && a.is_v() && !x.holds(d.0, a.v() as u32) {
                                    return Err(format!("check: block {b}, instruction {n}: {d:?} does not hold {a:?}"));
                                }
                            }
                        }
                        // Whatever names it.
                        if q.op == O::RELOAD && q.d.is_v() {
                            let (v, s) = (q.d.v() as u32, q.disp as u32);
                            if v != s {
                                x.forget(v);
                                x.alias(s, v);
                            }
                        }
                        inside = None;
                    }
                    Ev::Remat(k) => remat = Some(k),
                    Ev::Edge(e) => {
                        if let Some(e) = edge.replace(e) {
                            phis(&mut x, e);
                        }
                    }
                }
                ev += 1;
            }
            if i == bl.end {
                break;
            }
            let q = &f.insts[i as usize];
            let written = if q.d.is_p() { q.d.bit() } else { 0 } | if q.op == O::XCHG && q.b.is_p() { q.a.bit() | q.b.bit() } else { 0 };
            if written & !f.usable != 0 {
                return Err(format!("check: block {b}: {} writes a register that the caller keeps", q.op.name()));
            }
            if let Some(k) = remat.take() {
                // (In its slot at once, when it is an immediate.)
                x.set(if q.op == O::ST { 32 + q.disp as u32 } else { place(q.d) }, vec![REM | k]);
                continue;
            }
            // The operation itself is the last thing written for an instruction.
            let last = ev < f.trace.len() && f.trace[ev].0 == i + 1 && matches!(f.trace[ev].1, Ev::End(_));
            let real = inside.filter(|&n| last && !matches!(m.insts[n as usize].op, O::PCOPY | O::COPY | O::SPILL | O::RELOAD));
            let Some(n) = real else {
                if !x.step(q) {
                    return Err(format!("check: block {b}: {} is not a copy", q.op.name()));
                }
                continue;
            };
            let o = &m.insts[n as usize];
            let mut read: Vec<u32> = [q.a, q.b, q.base, q.idx, q.d].iter().filter(|r| r.is_p()).map(|r| r.0).collect();
            if o.base == R::SLOT && o.has(MFl::MEM) {
                let at = 32 + f.home[o.disp as usize];
                read.push(at);
                if !x.holds(at, o.disp as u32) {
                    return Err(format!("check: block {b}, instruction {n} {}: slot of v{} not written", o.op.name(), o.disp));
                }
            }
            for r in o.uses() {
                if r.is_v() && !read.iter().any(|&p| x.holds(p, r.v() as u32)) {
                    if std::env::var_os("ZX_WHY").is_some() {
                        // Edges on which the value is lost, first ones found by the walk last.
                        let v = r.v() as u32;
                        let has = |b: usize| entry[b].as_ref().is_some_and(|s| s.iter().any(|x| x.1 == v));
                        for (b2, q) in f.blocks.iter().enumerate() {
                            let outs: Vec<u32> = if b2 < m.blocks.len() {
                                (m.blocks[b2].succs.0..m.blocks[b2].succs.1).map(|e| f.edge_to[e as usize]).collect()
                            } else {
                                vec![q.to[0]]
                            };
                            for t in outs {
                                if has(b2) && entry[t as usize].is_some() && !has(t as usize) {
                                    eprintln!("v{v} lost between b{b2} {:?} and b{t}", x.of(read[0]));
                                }
                            }
                        }
                    }
                    return Err(format!("check: block {b}, instruction {n} {}: {r:?} is not where it is read", o.op.name()));
                }
            }
            let (_, _, clobbers) = m.implicit(o);
            for r in 0..32 {
                if clobbers >> r & 1 != 0 {
                    x.set(r, Vec::new());
                }
            }
            if q.d.is_p() {
                x.set(q.d.0, Vec::new());
            }
            each_def(m, o, |v| {
                x.forget(v.v() as u32);
                if q.d.is_p() {
                    x.s.insert((q.d.0, v.v() as u32));
                }
            });
            // An operation on a slot leaves another value in it.
            if o.base == R::SLOT
                && let Some(v) = o.b.as_slot()
            {
                x.forget(v as u32);
                x.set(32 + f.home[o.disp as usize], vec![v as u32]);
            }
            // A rematerialized definition is as good as a new one.
            if o.d.is_v() && q.d.is_p() {
                let rem = m.vregs[o.d.v()].remat;
                if rem != 0 {
                    x.s.insert((q.d.0, REM | (rem - 1)));
                }
            }
        }
        if let Some(e) = edge {
            phis(&mut x, e);
        }
        // Ways out.
        let outs: Vec<(u32, Option<u32>)> = if b < m.blocks.len() {
            (m.blocks[b].succs.0..m.blocks[b].succs.1).map(|e| (f.edge_to[e as usize], Some(e))).collect()
        } else {
            vec![(bl.to[0], None)]
        };
        for (t, e) in outs {
            let t = t as usize;
            let mut y = Names { m, s: x.s.clone() };
            // The names change where the copies of the edge are: at its end, at the start of the target, or in between.
            if let Some(e) = e
                && t < m.blocks.len()
                && !f.edge_late[e as usize]
            {
                phis(&mut y, e);
            }
            let mut s: State = y.s.into_iter().collect();
            s.sort_unstable();
            // What a undefined input gave a name to is right anywhere.
            let any: Vec<u32> = s.iter().filter(|x| x.0 == u32::MAX).map(|x| x.1).collect();
            let old = entry[t].take();
            let new = match &old {
                None => s,
                Some(o) => {
                    let o_any: Vec<u32> = o.iter().filter(|x| x.0 == u32::MAX).map(|x| x.1).collect();
                    let mut r: State = s.iter().filter(|x| o.binary_search(x).is_ok() || o_any.contains(&x.1)).copied().collect();
                    r.extend(o.iter().filter(|x| any.contains(&x.1)));
                    r.sort_unstable();
                    r.dedup();
                    r
                }
            };
            if old.as_ref() != Some(&new) {
                work.push(t);
            }
            entry[t] = Some(new);
        }
    }
    Ok(())
}
