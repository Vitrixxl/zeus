//! Where the frame is set up: only around the blocks that need it, when the hot path can do without.
//!
//! Each block runs either with the frame or without. Changing costs a prologue or an epilogue on the edge: the cheapest
//! assignment is a minimum cut, approached by letting blocks join their neighbours as long as it pays.
use crate::finish::Fin;
use crate::live::{Live, NONE};
use crate::mir::*;

struct Graph {
    /// Outgoing edges: source, target, frequency.
    edges: Vec<(u32, u32, f32)>,
    freq: Vec<f32>,
    /// Ends the function by returning.
    ret: Vec<bool>,
}

/// Which blocks run with the frame, and how often per call it is set up or undone; `None` when nothing beats setting it up at the
/// start. `needs`: those that cannot do without.
fn solve(g: &Graph, needs: &[bool]) -> Option<(Vec<bool>, f32)> {
    let n = g.freq.len();
    if needs[0] || n < 2 {
        return None;
    }
    // Neighbours both ways, and the weight of the way out (entry, returns), which wants no frame.
    let mut near: Vec<Vec<(u32, f32)>> = vec![Vec::new(); n];
    for &(a, b, w) in &g.edges {
        near[a as usize].push((b, w.max(1e-9)));
        near[b as usize].push((a, w.max(1e-9)));
    }
    let out = |b: usize| if b == 0 { g.freq[0] } else { 0.0 } + if g.ret[b] { g.freq[b] } else { 0.0 };
    let mut on = needs.to_vec();
    let mut work: Vec<u32> = (0..n as u32).filter(|&b| on[b as usize]).collect();
    let mut steps = 0;
    while let Some(b) = work.pop() {
        for k in 0..near[b as usize].len() {
            let t = near[b as usize][k].0 as usize;
            if on[t] {
                continue;
            }
            let (mut with, mut without) = (0.0, out(t));
            for &(o, w) in &near[t] {
                if on[o as usize] {
                    with += w;
                } else if o as usize != t {
                    without += w;
                }
            }
            if with >= without * 0.999 {
                on[t] = true;
                work.push(t as u32);
            }
            steps += near[t].len();
            if steps > 200 * n + 1000 {
                return None;
            }
        }
    }
    if on[0] {
        return None;
    }
    let mut cost: f32 = (0..n).filter(|&b| on[b] && g.ret[b]).map(|b| g.freq[b]).sum();
    let usual: f32 = g.freq[0] + (0..n).filter(|&b| g.ret[b]).map(|b| g.freq[b]).sum::<f32>();
    let mut places = 0;
    for &(a, b, w) in &g.edges {
        if on[a as usize] != on[b as usize] {
            cost += w;
            places += 1;
        }
    }
    (cost < 0.8 * usual && places <= 12).then_some((on, cost))
}

/// Blocks that memory of the frame must survive: between two accesses to an alloca (`touches`), or between the store of a slot and
/// a later load. Adds them to `needs`.
fn keep_memory(n: usize, edges: &[(u32, u32, f32)], touches: &[bool], slots: Option<(&[u64], &[u64])>, needs: &mut [bool]) {
    if touches.iter().any(|&t| t) {
        let (mut after, mut before) = (touches.to_vec(), touches.to_vec());
        loop {
            let mut changed = false;
            for &(a, b, _) in edges {
                let (a, b) = (a as usize, b as usize);
                if after[a] && !after[b] {
                    (after[b], changed) = (true, true);
                }
                if before[b] && !before[a] {
                    (before[a], changed) = (true, true);
                }
            }
            if !changed {
                break;
            }
        }
        (0..n).for_each(|b| needs[b] |= after[b] && before[b]);
    }
    // Slots that some path from here loads before any store.
    if let Some((load, store)) = slots {
        let mut live = load.to_vec();
        loop {
            let mut changed = false;
            for &(a, b, _) in edges.iter().rev() {
                let (a, b) = (a as usize, b as usize);
                let new = live[a] | live[b] & !store[a];
                changed |= new != live[a];
                live[a] = new;
            }
            if !changed {
                break;
            }
        }
        (0..n).for_each(|b| needs[b] |= live[b] != 0);
    }
}

/// The plan for the final code. `memory`: the frame holds things (it is not all under rsp).
pub fn plan(m: &MFunc, f: &Fin, mut needs: Vec<bool>, memory: bool) -> Option<Vec<bool>> {
    let n = f.blocks.len();
    let mut g = Graph { edges: Vec::new(), freq: f.blocks.iter().map(|b| b.freq).collect(), ret: vec![false; n] };
    let mut preds = vec![0u32; n];
    for b in 0..n {
        let bl = &f.blocks[b];
        g.ret[b] = bl.end > bl.first && matches!(f.insts[bl.end as usize - 1].op, O::RET | O::TAILCALL);
        let s = g.edges.len();
        match bl.term {
            Term::End if b < m.blocks.len() => {
                let (s, e) = m.blocks[b].succs;
                g.edges.extend((s..e).map(|k| (b as u32, f.edge_to[k as usize], bl.freq * m.edges[k as usize].prob)));
            }
            Term::End => {}
            Term::Jmp => g.edges.push((b as u32, bl.to[0], bl.freq)),
            _ if bl.to[1] == NONE => g.edges.push((b as u32, bl.to[0], bl.freq)),
            _ => {
                g.edges.push((b as u32, bl.to[0], bl.freq * bl.prob));
                g.edges.push((b as u32, bl.to[1], bl.freq * (1.0 - bl.prob)));
            }
        }
        g.edges[s..].iter().for_each(|e| preds[e.1 as usize] += 1);
    }
    if memory {
        // One bit per slot; past 64 they share.
        let mut names: Vec<i32> = Vec::new();
        let (mut load, mut store, mut touches) = (vec![0u64; n], vec![0u64; n], vec![false; n]);
        for b in 0..n {
            for i in &f.insts[f.blocks[b].first as usize..f.blocks[b].end as usize] {
                touches[b] |= i.base == R::FRAME;
                if i.base != R::SLOT {
                    continue;
                }
                let k = names.iter().position(|&x| x == i.disp).unwrap_or_else(|| {
                    names.push(i.disp);
                    names.len() - 1
                });
                let writes = i.op == O::ST || i.op.is_vec() && i.op.shape() == Shape::Store;
                if !writes {
                    load[b] |= 1 << (k % 64) & !store[b];
                } else if k < 63 {
                    store[b] |= 1 << k;
                }
            }
        }
        // (A shared bit is never known to be stored.)
        if names.len() > 63 {
            store.iter_mut().for_each(|s| *s = 0);
        }
        keep_memory(n, &g.edges, &touches, Some((&load, &store)), &mut needs);
    }
    let (on, _) = solve(&g, &needs)?;
    // Nothing can be put on the way to a landing pad, or to a block whose address is in a table shared with others.
    let blocked = g.edges.iter().any(|&(a, b, _)| {
        let (a, b) = (a as usize, b as usize);
        on[a] != on[b] && (f.blocks[b].pad.is_some() || f.blocks[a].term == Term::End && f.blocks[b].ir != NONE && preds[b] > 1)
    });
    (!blocked).then_some(on)
}

/// The same question before registers are chosen, when only calls and memory in the frame are known to need it.
pub fn early(m: &MFunc, l: &Live) -> Option<(Vec<bool>, f32)> {
    if m.special || m.guard.is_some() || m.frame_pointer || m.dynamic || !m.calls_any || m.sjlj || !m.asms.is_empty() {
        return None;
    }
    let mut g = Graph { edges: Vec::with_capacity(m.edges.len()), freq: m.blocks.iter().map(|b| b.freq).collect(), ret: Vec::new() };
    let mut needs = Vec::with_capacity(m.blocks.len());
    let mut touches = Vec::with_capacity(m.blocks.len());
    for (b, bl) in m.blocks.iter().enumerate() {
        let insts = &m.insts[bl.first as usize..bl.end as usize];
        g.ret.push(insts.last().is_some_and(|i| matches!(i.op, O::RET | O::TAILCALL)));
        needs.push(
            bl.pad.is_some()
                || l.press[b] > 9
                || insts.iter().any(|i| {
                    matches!(i.op, O::CALL | O::TLSGD | O::TLSLD | O::FRAMEADDR | O::VASAVE) || matches!(i.base, R::FRAME | R::ARGS)
                }),
        );
        touches.push(insts.iter().any(|i| i.base == R::FRAME));
        g.edges.extend(m.succs(b).iter().map(|e| (e.from, e.to, bl.freq * e.prob)));
    }
    keep_memory(m.blocks.len(), &g.edges, &touches, None, &mut needs);
    solve(&g, &needs)
}
