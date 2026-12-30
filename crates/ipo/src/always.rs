//! What must be inlined whatever the level.
use crate::calls::same_shape;
use crate::inline::Inliner;
use crate::summary::Summary;
use crate::{Options, par};
use zeus_ir::*;

/// The function a call runs, if it has a body here and is called as it is.
fn body(ctx: &Ctx, f: &Func, v: Val) -> Option<u32> {
    if !matches!(f.op(v), Op::Call | Op::Invoke) {
        return None;
    }
    let SymKind::Func { sig, body, .. } = ctx.sym(f.callee_sym(v)?).kind else { return None };
    same_shape(ctx.get_sig(sig), ctx.get_sig(SigId(f.inst(v).c))).then_some(body)?
}

/// Inlines the functions marked `alwaysinline`, and only them, in all code: for a compilation without optimization. Some exist nowhere
/// else (the C++ library's, in its shared library), or only make sense in their caller. True if something changed.
pub fn inline_always(m: &mut Module, opts: &Options) -> bool {
    let marked = |f: &Func| f.attrs.has(FnAttr::ALWAYSINLINE);
    let mut changed = false;
    // Those that call no other first: the others have become so at the next turn. One that calls itself never does.
    for _ in 0..64 {
        let ctx = &m.ctx;
        let calls = |f: &Func, to: &dyn Fn(u32) -> bool| {
            f.layout.iter().any(|&b| f.block_insts(b).any(|v| body(ctx, f, v).is_some_and(to)))
        };
        let is_marked: Vec<bool> = m.funcs.iter().map(marked).collect();
        let bodies: Vec<(u32, Func, Summary)> = (m.funcs.iter().enumerate())
            .filter(|(_, f)| marked(f) && !calls(f, &|c| is_marked[c as usize]))
            .map(|(k, f)| (k as u32, f.clone(), Summary::new(ctx, f)))
            .collect();
        if bodies.is_empty() {
            break;
        }
        let done = par::map(&mut m.funcs, opts.threads, |f| f.insts.len(), |_, f, inl: &mut Inliner| {
            let mut sites: Vec<(Val, usize)> = Vec::new();
            for &b in &f.layout {
                for v in f.block_insts(b) {
                    if let Some(c) = body(ctx, f, v)
                        && let Ok(at) = bodies.binary_search_by_key(&c, |b| b.0)
                    {
                        sites.push((v, at));
                    }
                }
            }
            if sites.is_empty() {
                return false;
            }
            let cfg = Cfg::new(f);
            let freq = Freq::new(ctx, f, &cfg, &Loops::new(&cfg, &Dom::new(&cfg)));
            inl.begin(f, &freq.block);
            let mut any = false;
            for (v, at) in sites {
                let (_, g, s) = &bodies[at];
                if !inl.dead.has(f.block_of(v).ix()) && Inliner::can(ctx, f, v, g, s) {
                    inl.inline(ctx, f, v, g, s);
                    any = true;
                }
            }
            if any {
                inl.end(f);
            }
            any
        });
        if !done.contains(&true) {
            break;
        }
        changed = true;
    }
    changed
}
