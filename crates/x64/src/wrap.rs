//! Where the frame is set up: only around the blocks that need it, when the hot path can do without.
//!
//! Each block runs either with the frame or without. Changing costs a prologue or an epilogue on the edge: the cheapest
//! assignment is a minimum cut, approached by letting blocks join their neighbours as long as it pays.
use crate::finish::Fin;
use crate::live::NONE;
use crate::mir::*;

/// Finds the blocks that run with the frame; `None`: all of them, as usual. `needs`: those that cannot do without.
pub fn plan(m: &MFunc, f: &Fin, needs: &[bool]) -> Option<Vec<bool>> {
    let n = f.blocks.len();
    if needs[0] || n < 2 {
        return None;
    }
    let reach = |b: usize| -> Vec<(usize, f32)> {
        let bl = &f.blocks[b];
        match bl.term {
            Term::End if b < m.blocks.len() => {
                let (s, e) = m.blocks[b].succs;
                (s..e).map(|k| (f.edge_to[k as usize] as usize, bl.freq * m.edges[k as usize].prob)).collect()
            }
            Term::End => Vec::new(),
            Term::Jmp => vec![(bl.to[0] as usize, bl.freq)],
            _ if bl.to[1] == NONE => vec![(bl.to[0] as usize, bl.freq)],
            _ => vec![(bl.to[0] as usize, bl.freq * bl.prob), (bl.to[1] as usize, bl.freq * (1.0 - bl.prob))],
        }
    };
    // Neighbours both ways, and the weight of the way out (entry, returns), which wants no frame.
    let mut near: Vec<Vec<(u32, f32)>> = vec![Vec::new(); n];
    let mut out = vec![0f32; n];
    out[0] = f.blocks[0].freq;
    for b in 0..n {
        for (t, w) in reach(b) {
            let w = w.max(1e-9);
            near[b].push((t as u32, w));
            near[t].push((b as u32, w));
        }
        let bl = &f.blocks[b];
        if bl.end > bl.first && matches!(f.insts[bl.end as usize - 1].op, O::RET | O::TAILCALL) {
            out[b] += bl.freq;
        }
    }
    let mut on = needs.to_vec();
    let mut work: Vec<u32> = (0..n as u32).filter(|&b| on[b as usize]).collect();
    // What touches the frame region, from its edge outwards.
    let mut steps = 0;
    while let Some(b) = work.pop() {
        for &(t, _) in &near[b as usize] {
            let t = t as usize;
            if on[t] {
                continue;
            }
            let with: f32 = near[t].iter().filter(|x| on[x.0 as usize]).map(|x| x.1).sum();
            let without: f32 = near[t].iter().filter(|x| !on[x.0 as usize] && x.0 as usize != t).map(|x| x.1).sum::<f32>() + out[t];
            if with >= without * 0.999 {
                on[t] = true;
                work.push(t as u32);
                work.push(b);
            }
            steps += 1;
            if steps > 100 * n {
                return None;
            }
        }
    }
    if on[0] {
        return None;
    }
    let (mut cost, mut places) = (0f32, 0);
    let mut usual = f.blocks[0].freq;
    for b in 0..n {
        let bl = &f.blocks[b];
        let ends = bl.end > bl.first && matches!(f.insts[bl.end as usize - 1].op, O::RET | O::TAILCALL);
        if ends {
            usual += bl.freq;
            if on[b] {
                cost += bl.freq;
            }
        }
        for (t, w) in reach(b) {
            if on[b] != on[t] {
                cost += w;
                places += 1;
                // Nothing can be put on the way to a landing pad or through a table shared with others.
                if f.blocks[t].pad.is_some() || bl.term == Term::End && f.blocks[t].ir != NONE && near[t].len() > 1 {
                    return None;
                }
            }
        }
    }
    (cost < 0.8 * usual && places <= 12).then_some(on)
}
