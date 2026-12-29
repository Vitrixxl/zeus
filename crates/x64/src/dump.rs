//! Machine IR as text.
use crate::color::{Color, NOWHERE, SLOT, SPLIT};
use crate::finish::Fin;
use crate::mir::*;
use std::fmt::Write;

fn addr(m: &MFunc, a: Addr) -> String {
    let mut s = String::from("[");
    let mut sep = "";
    if a.base.is_some() {
        let _ = write!(s, "{:?}", a.base);
        sep = " + ";
    }
    if let Some(n) = a.idx.as_sym() {
        let _ = write!(s, "{sep}{:?}:{}", m.syms[n as usize].kind, m.syms[n as usize].id);
        sep = " + ";
    } else if a.idx.is_some() {
        let _ = write!(s, "{sep}{:?}*{}", a.idx, 1 << a.scale);
        sep = " + ";
    }
    if a.disp != 0 || sep.is_empty() {
        let _ = write!(s, "{sep}{}", a.disp);
    }
    s + "]"
}

pub fn inst(m: &MFunc, i: &MInst) -> String {
    let mut s = String::new();
    if i.d.is_some() {
        let _ = write!(s, "{:?} = ", i.d);
    }
    let _ = write!(s, "{}", i.op.name());
    if !i.op.is_vec() {
        let _ = write!(s, ".{:?}", i.size());
    }
    if i.has(MFl::Y) {
        s.push_str(".y");
    }
    if matches!(i.op, O::CMOV | O::SETCC | O::SETCCM) {
        let _ = write!(s, ".{:?}", i.cond());
    }
    if i.op == O::MOVSX {
        let _ = write!(s, ">{:?}", i.size2());
    }
    if i.has(MFl::LOCK) {
        s.push_str(" lock");
    }
    if i.has(MFl::FLAGS) {
        s.push_str(" !");
    }
    if i.op == O::PCOPY {
        for p in m.pairs(i).chunks_exact(2) {
            let _ = write!(s, " {:?}<-{:?}", R(p[0]), R(p[1]));
        }
        return s;
    }
    if i.op == O::MOVI {
        let _ = write!(s, " {:#x}", i.imm64());
        return s;
    }
    for r in [i.a, i.b] {
        if r.is_some() {
            let _ = write!(s, " {r:?}");
        }
    }
    if i.has(MFl::MEM) {
        let _ = write!(s, " {}", addr(m, i.addr()));
    } else {
        for r in [i.base, i.idx] {
            if r.is_some() {
                let _ = write!(s, " {r:?}");
            }
        }
    }
    if i.has(MFl::IMM) || i.imm != 0 {
        let _ = write!(s, " #{}", i.imm);
    }
    s
}

pub fn machine(s: &mut String, title: &str, m: &MFunc, c: Option<&Color>) {
    let _ = writeln!(s, "---- {title}");
    for (b, bl) in m.blocks.iter().enumerate() {
        let _ = write!(s, "b{b}: freq {:.3}", bl.freq);
        if bl.header {
            s.push_str(" header");
        }
        for &p in &m.phis[bl.phis.0 as usize..bl.phis.1 as usize] {
            let _ = write!(s, " {p:?}");
        }
        s.push('\n');
        for n in bl.first..bl.end {
            let _ = writeln!(s, "  {n:4} {}", inst(m, &m.insts[n as usize]));
        }
        let _ = write!(s, "       {:?}", bl.term);
        for e in m.succs(b) {
            let _ = write!(s, " b{}({:.3})", e.to, e.prob);
            for a in crate::live::edge_args(m, e) {
                let _ = write!(s, " {a:?}");
            }
        }
        s.push('\n');
    }
    if let Some(c) = c {
        for v in 0..m.vregs.len() {
            match c.loc[v] {
                NOWHERE => {}
                SPLIT => {
                    let _ = write!(s, "v{v}:");
                    for p in c.pieces_of(v) {
                        let r = if p.reg == SLOT { "slot".into() } else { format!("{:?}", R::phys(p.reg)) };
                        let _ = write!(s, " {}..{} {r}", p.s, p.e);
                    }
                    s.push('\n');
                }
                r => {
                    let _ = write!(s, "v{v}: {:?}  ", R::phys(r));
                }
            }
        }
        s.push('\n');
    }
}

pub fn last(s: &mut String, m: &MFunc, f: &Fin) {
    let _ = writeln!(s, "---- final");
    for (b, bl) in f.blocks.iter().enumerate() {
        let _ = writeln!(s, "b{b}: freq {:.3}", bl.freq);
        for n in bl.first..bl.end {
            let _ = writeln!(s, "  {}", inst(m, &f.insts[n as usize]));
        }
        let _ = writeln!(s, "  {:?} {:?}", bl.term, bl.to);
    }
}
