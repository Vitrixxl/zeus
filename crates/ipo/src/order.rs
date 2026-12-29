//! Puts functions that call each other next to each other, and cold ones at the end: fewer pages and cache lines at run time.
use crate::calls::CallGraph;
use crate::{Options, par};
use zeus_ir::*;

/// A group of functions stops growing at about the size of a page of code, in instructions.
const GROUP: u32 = 1200;

/// Reorders `m.funcs`: the code generator emits them in that order.
pub fn run(m: &mut Module, opts: &Options) {
    let n = m.funcs.len();
    let cg = CallGraph::new(m, opts.threads);
    let ctx = &m.ctx;
    // Weight of each call: how often its block runs, times how often the caller does when a profile tells.
    let edges: Vec<(u32, Vec<(u32, f32)>)> = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |k, f, _: &mut ()| {
        let size = f.layout.iter().map(|&b| f.block_insts(b).count() as u32).sum();
        if cg.sites[k].is_empty() {
            return (size, Vec::new());
        }
        let cfg = Cfg::new(f);
        let q = Freq::new(ctx, f, &cfg, &Loops::new(&cfg, &Dom::new(&cfg)));
        let calls = f.entry_count.map_or(1.0, |n| n as f32);
        let mut e: Vec<(u32, f32)> = cg.sites[k].iter().map(|s| (s.callee, q.of(f.block_of(s.call)) * calls)).collect();
        e.sort_by_key(|x| x.0);
        e.dedup_by(|b, a| {
            let same = a.0 == b.0;
            if same {
                a.1 += b.1;
            }
            same
        });
        (size, e)
    });
    // Each function goes after the caller that calls it most (Ottoni and Maher's C3, over static weights).
    let mut heat = vec![0f32; n];
    let mut best: Vec<(f32, u32)> = vec![(0.0, u32::MAX); n];
    for (k, (_, e)) in edges.iter().enumerate() {
        for &(c, w) in e {
            heat[c as usize] += w;
            if w > best[c as usize].0 && c as usize != k {
                best[c as usize] = (w, k as u32);
            }
        }
    }
    let cold = |k: usize| m.funcs[k].attrs.has(FnAttr::COLD) || m.funcs[k].entry_count == Some(0);
    let mut by_heat: Vec<u32> = (0..n as u32).filter(|&k| !cold(k as usize)).collect();
    by_heat.sort_by(|&a, &b| heat[b as usize].total_cmp(&heat[a as usize]).then(a.cmp(&b)));
    let mut group: Vec<u32> = (0..n as u32).collect();
    let mut members: Vec<Vec<u32>> = (0..n as u32).map(|k| vec![k]).collect();
    let mut size: Vec<u32> = edges.iter().map(|e| e.0).collect();
    for &k in &by_heat {
        let caller = best[k as usize].1;
        if caller == u32::MAX || cold(caller as usize) {
            continue;
        }
        let (a, b) = (group[caller as usize] as usize, group[k as usize] as usize);
        if a == b || size[a] + size[b] > GROUP {
            continue;
        }
        let moved = std::mem::take(&mut members[b]);
        moved.iter().for_each(|&f| group[f as usize] = a as u32);
        members[a].extend(moved);
        size[a] += size[b];
    }
    // Groups stay in the order of their first function, which keeps files together; cold functions go last.
    let mut order: Vec<u32> = Vec::with_capacity(n);
    order.extend(members.iter().enumerate().filter(|(k, _)| !cold(*k)).flat_map(|(_, l)| l));
    order.extend((0..n as u32).filter(|&k| cold(k as usize)));
    debug_assert_eq!(order.len(), n);
    let mut old: Vec<Option<Func>> = std::mem::take(&mut m.funcs).into_iter().map(Some).collect();
    for (new, &k) in order.iter().enumerate() {
        let f = old[k as usize].take().expect("each function appears once");
        if let SymKind::Func { body, .. } = &mut m.ctx.syms[f.sym.0 as usize].kind {
            *body = Some(new as u32);
        }
        m.funcs.push(f);
    }
}
