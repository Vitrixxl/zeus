//! Calls: what the callee is known to do gets written on them, and who calls whom.
use crate::par;
use zeus_ir::util::Map;
use zeus_ir::*;

/// What a callee tells its callers through the attributes of a call.
pub(crate) const FACTS: FnAttr = FnAttr(
    FnAttr::NOUNWIND.0
        | FnAttr::NORETURN.0
        | FnAttr::READNONE.0
        | FnAttr::READONLY.0
        | FnAttr::WRITEONLY.0
        | FnAttr::ARGMEMONLY.0
        | FnAttr::WILLRETURN.0
        | FnAttr::RETURNS_TWICE.0
        | FnAttr::COLD.0
        | FnAttr::ALLOC.0,
);
/// Attributes of a parameter that are facts; the others are part of the calling convention.
pub(crate) const PARAM_FACTS: ParamAttr = ParamAttr(
    ParamAttr::NOALIAS.0
        | ParamAttr::NONNULL.0
        | ParamAttr::READONLY.0
        | ParamAttr::READNONE.0
        | ParamAttr::WRITEONLY.0
        | ParamAttr::NOCAPTURE.0
        | ParamAttr::RETURNED.0
        | ParamAttr::NOUNDEF.0
        | ParamAttr::NOFREE.0,
);

/// The signature, body and attributes of a function symbol.
#[inline]
pub(crate) fn func_kind(ctx: &Ctx, s: Sym) -> Option<(SigId, Option<u32>, FnAttr)> {
    match ctx.sym(s).kind {
        SymKind::Func { sig, body, attrs } => Some((sig, body, attrs)),
        _ => None,
    }
}

/// Same types in the same places: a call can be matched with the function parameter by parameter.
pub(crate) fn same_shape(a: &Sig, b: &Sig) -> bool {
    a.ret == b.ret && a.params == b.params && a.vararg == b.vararg && a.cc == b.cc
}

fn add_facts(p: &mut Param, q: Param) {
    p.attrs |= ParamAttr(q.attrs.0 & PARAM_FACTS.0);
    if !p.attrs.has(ParamAttr::BYVAL) {
        p.align = p.align.max(q.align);
        p.size = p.size.max(q.size);
    }
}

/// Drops what is only the default.
pub(crate) fn trim(mut p: Vec<Param>) -> Box<[Param]> {
    while p.last() == Some(&Param::default()) {
        p.pop();
    }
    p.into()
}

/// The signature of a call, with what the callee's says on top.
fn merged(call: &Sig, callee: &Sig) -> Sig {
    let mut s = call.clone();
    add_facts(&mut s.ret_attr, callee.ret_attr);
    let mut p = s.param_attrs.to_vec();
    p.resize(p.len().max(callee.param_attrs.len()), Param::default());
    p.iter_mut().zip(&callee.param_attrs).for_each(|(p, &q)| add_facts(p, q));
    s.param_attrs = trim(p);
    s
}

/// The signature without anything it claims about pointers and values: only how to call.
pub(crate) fn bare(s: &Sig) -> Sig {
    let strip = |p: &Param| {
        let attrs = ParamAttr(p.attrs.0 & !PARAM_FACTS.0);
        if attrs.has(ParamAttr::BYVAL) { Param { attrs, ..*p } } else { Param { attrs, align: 0, size: 0 } }
    };
    Sig { ret_attr: strip(&s.ret_attr), param_attrs: trim(s.param_attrs.iter().map(strip).collect()), ..s.clone() }
}

/// Brings every direct call up to date with the attributes and signature of the function it names.
pub fn refresh(m: &mut Module, threads: usize) {
    // `__errno_location` is no longer `const` (see `libc::annotate`).
    let errno = m.ctx.syms.iter().position(|s| m.ctx.bytes(s.name) == b"__errno_location").map(|i| Sym(i as u32));
    let todo: Vec<Vec<(Val, SigId, SigId)>> = par::map_funcs(m, threads, |ctx, f, _: &mut ()| {
        let mut todo = Vec::new();
        for i in 0..f.insts.len() {
            let v = Val(i as u32);
            let inst = f.insts[i];
            if !matches!(inst.op, Op::Call | Op::Invoke) {
                continue;
            }
            let Some(s) = f.callee_sym(v) else { continue };
            let Some((sig, _, attrs)) = func_kind(ctx, s) else { continue };
            let mut sub = inst.sub | (attrs.0 & FACTS.0) as u16;
            if Some(s) == errno {
                sub &= !(FnAttr::READNONE.0 as u16);
            }
            f.insts[i].sub = sub;
            if inst.c != sig.0 {
                todo.push((v, SigId(inst.c), sig));
            }
        }
        todo
    });
    let mut known: Map<(SigId, SigId), SigId> = Map::default();
    let mut any = false;
    for &(_, a, b) in todo.iter().flatten() {
        known.entry((a, b)).or_insert_with(|| {
            if !same_shape(m.ctx.get_sig(a), m.ctx.get_sig(b)) {
                return a;
            }
            let s = merged(m.ctx.get_sig(a), m.ctx.get_sig(b));
            let id = m.ctx.sig(s);
            any |= id != a;
            id
        });
    }
    if any {
        for (f, todo) in m.funcs.iter_mut().zip(&todo) {
            for (v, a, b) in todo {
                f.inst_mut(*v).c = known[&(*a, *b)].0;
            }
        }
    }
}

/// One direct call to a function that has a body.
#[derive(Copy, Clone, Debug)]
pub struct Site {
    pub call: Val,
    /// Index in `Module::funcs`.
    pub callee: u32,
    /// In a loop, as far as the order of the blocks tells.
    pub again: bool,
}

/// Direct calls and references between the functions of a module. Indices are those of `Module::funcs`.
#[derive(Default)]
pub struct CallGraph {
    /// Direct calls of each function, in layout order.
    pub sites: Vec<Vec<Site>>,
    /// Other functions with a body each one names (address taken in it), sorted, without duplicates.
    pub refs: Vec<Vec<u32>>,
    /// Number of direct calls to each function.
    pub ncalls: Vec<u32>,
    /// One of them is in a loop.
    pub again: Vec<bool>,
    /// The function may be called by something else than the direct calls listed here: visible, or its address is used.
    pub escapes: Vec<bool>,
}

impl CallGraph {
    pub fn new(m: &mut Module, threads: usize) -> CallGraph {
        let mut g = CallGraph::default();
        g.update(m, threads, &vec![true; m.funcs.len()]);
        g
    }
    /// Brings the graph up to date when the code of the `touched` functions changed; `m.funcs` must be the same as before.
    pub(crate) fn update(&mut self, m: &mut Module, threads: usize, touched: &[bool]) {
        let n = m.funcs.len();
        let g = self;
        g.sites.resize_with(n, Vec::new);
        g.refs.resize_with(n, Vec::new);
        let ctx = &m.ctx;
        let new = par::map(&mut m.funcs, threads, |f| f.insts.len(), |k, f, _: &mut ()| touched[k].then(|| scan(ctx, f)));
        for (k, (sites, refs)) in new.into_iter().enumerate().filter_map(|(k, x)| Some((k, x?))) {
            (g.sites[k], g.refs[k]) = (sites, refs);
        }
        (g.ncalls, g.escapes, g.again) = (vec![0; n], vec![false; n], vec![false; n]);
        for s in g.sites.iter().flatten() {
            g.ncalls[s.callee as usize] += 1;
            g.again[s.callee as usize] |= s.again;
        }
        g.refs.iter().flatten().for_each(|&r| g.escapes[r as usize] = true);
        // What names a function outside of the bodies.
        let escapes = &mut g.escapes;
        let mut take = |s: Sym| {
            if let Some((_, Some(b), _)) = func_kind(&m.ctx, resolve(&m.ctx, s)) {
                escapes[b as usize] = true;
            }
        };
        m.ctx.relocs.iter().for_each(|r| take(r.sym));
        m.ctx.ctors.iter().chain(&m.ctx.dtors).for_each(|c| take(c.1));
        for (i, s) in m.ctx.syms.iter().enumerate() {
            match s.kind {
                SymKind::Alias { target, .. } => take(target),
                SymKind::IFunc { resolver } => take(resolver),
                SymKind::Func { body: Some(_), .. } if s.used || !s.linkage.is_local() => take(Sym(i as u32)),
                _ => {}
            }
        }
        m.funcs.iter().filter_map(|f| f.personality).for_each(&mut take);
    }
    /// Functions so that callees come before callers; in a cycle, some calls go backwards. Also gives the number of each strongly
    /// connected component (of direct calls), in that order.
    pub fn bottom_up_order(&self) -> (Vec<u32>, Vec<u32>) {
        let n = self.sites.len();
        // Components of calls and references together first, so that a function follows those whose address it takes; then
        // of calls alone inside each.
        let both: Vec<Vec<u32>> = (0..n)
            .map(|i| self.sites[i].iter().map(|s| s.callee).chain(self.refs[i].iter().copied()).collect())
            .collect();
        let mut group = vec![0u32; n];
        let mut outer: Vec<Vec<u32>> = Vec::new();
        let mut t = Tarjan::new(n);
        for r in 0..n as u32 {
            t.visit(r, &|i| &both[i as usize], &|_, _| true, &mut |c| {
                c.iter().for_each(|&f| group[f as usize] = outer.len() as u32);
                outer.push(c.to_vec());
            });
        }
        let calls: Vec<Vec<u32>> = self.sites.iter().map(|s| s.iter().map(|s| s.callee).collect()).collect();
        let mut order = Vec::with_capacity(n);
        let mut scc = vec![0; n];
        let mut next = 0;
        let mut t = Tarjan::new(n);
        // The search entered a component by the member it left last.
        for &root in outer.iter().flat_map(|c| c.iter().rev()) {
            t.visit(root, &|i| &calls[i as usize], &|a, b| group[a as usize] == group[b as usize], &mut |c| {
                c.iter().for_each(|&f| scc[f as usize] = next);
                order.extend_from_slice(c);
                next += 1;
            });
        }
        (order, scc)
    }
}

/// Follows aliases to what they stand for.
pub(crate) fn resolve(ctx: &Ctx, mut s: Sym) -> Sym {
    for _ in 0..16 {
        match ctx.sym(s).kind {
            SymKind::Alias { target, .. } => s = target,
            _ => break,
        }
    }
    s
}

/// Can an operand of such an instruction be the address of a symbol? The others need no look.
#[inline]
pub(crate) fn may_name(op: Op) -> bool {
    !(op.is_int_bin()
        || op.is_float_bin()
        || op.is_cast() && !matches!(op, Op::PtrToInt | Op::BitCast)
        || matches!(op, Op::CondBr | Op::Br | Op::Switch | Op::Alloca | Op::FCmp | Op::FNeg | Op::Fence | Op::Unreachable))
}

/// Longest table of functions worth a look.
const TABLE: usize = 64;

/// Marks the calls between a block and a jump back to it.
fn loops(f: &Func, sites: &mut [Site]) {
    if sites.is_empty() {
        return;
    }
    let mut at = vec![0u32; f.blocks.len()];
    for (k, b) in f.layout.iter().enumerate() {
        at[b.ix()] = k as u32;
    }
    // How many such stretches start and stop at each block.
    let mut edge = vec![0i32; f.layout.len() + 1];
    for (k, &b) in f.layout.iter().enumerate() {
        f.each_succ(f.term(b), |s| {
            let h = at[s.ix()] as usize;
            if h <= k {
                edge[h] += 1;
                edge[k + 1] -= 1;
            }
        });
    }
    let mut n = 0;
    for e in &mut edge {
        n += *e;
        *e = n;
    }
    for s in sites {
        s.again = edge[at[f.block_of(s.call).ix()] as usize] > 0;
    }
}

fn scan(ctx: &Ctx, f: &Func) -> (Vec<Site>, Vec<u32>) {
    let (mut sites, mut refs) = (Vec::new(), Vec::new());
    let body = |v: Val| {
        let i = f.inst(v);
        if !matches!(i.op, Op::SymAddr | Op::BlockAddr) {
            return None;
        }
        func_kind(ctx, resolve(ctx, Sym(i.a))).and_then(|k| k.1)
    };
    // The functions of a constant table (a vtable) are as good as named: a load from it may give one of them.
    let table = |v: Val, refs: &mut Vec<u32>| {
        let i = f.inst(v);
        if i.op == Op::SymAddr && matches!(ctx.sym(Sym(i.a)).kind, SymKind::Data { constant: true, .. }) {
            let relocs = ctx.init_relocs(Sym(i.a));
            if relocs.len() <= TABLE {
                refs.extend(relocs.iter().filter_map(|r| func_kind(ctx, r.sym)?.1));
            }
        }
    };
    for &b in &f.layout {
        for v in f.block_insts(b) {
            let i = *f.inst(v);
            if !may_name(i.op) {
                continue;
            }
            let mut skip = false;
            if i.op == Op::Call && i.flags.has(Fl::MUSTTAIL) {
                // Both signatures are bound to each other: neither may change.
                refs.extend(func_kind(ctx, f.sym).and_then(|k| k.1));
            } else if matches!(i.op, Op::Call | Op::Invoke)
                && let Some((sig, Some(callee), _)) = f.callee_sym(v).and_then(|s| func_kind(ctx, s))
                && (sig.0 == i.c || same_shape(ctx.get_sig(sig), ctx.get_sig(SigId(i.c))))
            {
                sites.push(Site { call: v, callee, again: false });
                skip = true;
            }
            f.each_operand(v, |o| {
                // The callee comes first.
                if std::mem::take(&mut skip) {
                    return;
                }
                match f.op(o) {
                    Op::SymAddr | Op::BlockAddr => {
                        refs.extend(body(o));
                        table(o, &mut refs);
                    }
                    Op::AggConst => walk_agg(f, o, &mut |x| refs.extend(body(x))),
                    _ => {}
                }
            });
        }
    }
    refs.sort_unstable();
    refs.dedup();
    loops(f, &mut sites);
    (sites, refs)
}

/// Calls `f` on every leaf of an AggConst.
pub(crate) fn walk_agg(func: &Func, v: Val, f: &mut impl FnMut(Val)) {
    let i = func.inst(v);
    for k in 0..i.b {
        let x = func.extra_vals(i.a, i.b)[k as usize];
        if func.op(x) == Op::AggConst { walk_agg(func, x, f) } else { f(x) }
    }
}

/// Tarjan's strongly connected components, without recursion.
struct Tarjan {
    index: Vec<u32>,
    low: Vec<u32>,
    on: Vec<bool>,
    stack: Vec<u32>,
    count: u32,
}

impl Tarjan {
    fn new(n: usize) -> Tarjan {
        Tarjan { index: vec![0; n], low: vec![0; n], on: vec![false; n], stack: Vec::new(), count: 0 }
    }
    /// Gives `out` each component reachable from `root` and not seen yet, those it leads to first. In a component, the members are
    /// in the order the search left them: a callee tends to come before its caller.
    fn visit<'a>(
        &mut self,
        root: u32,
        next: &impl Fn(u32) -> &'a [u32],
        follow: &impl Fn(u32, u32) -> bool,
        out: &mut impl FnMut(&[u32]),
    ) {
        if self.index[root as usize] != 0 {
            return;
        }
        let mut walk = vec![(root, 0usize)];
        let mut left: Vec<u32> = Vec::new();
        self.enter(root);
        while let Some(&mut (v, ref mut at)) = walk.last_mut() {
            if let Some(&w) = next(v).get(*at) {
                *at += 1;
                if follow(v, w) {
                    if self.index[w as usize] == 0 {
                        self.enter(w);
                        walk.push((w, 0));
                    } else if self.on[w as usize] {
                        self.low[v as usize] = self.low[v as usize].min(self.index[w as usize]);
                    }
                }
                continue;
            }
            walk.pop();
            left.push(v);
            if let Some(&(p, _)) = walk.last() {
                self.low[p as usize] = self.low[p as usize].min(self.low[v as usize]);
            }
            if self.low[v as usize] == self.index[v as usize] {
                let mut n = 0;
                while let Some(w) = self.stack.pop() {
                    self.on[w as usize] = false;
                    n += 1;
                    if w == v {
                        break;
                    }
                }
                // Its members are the last ones the search left.
                let from = left.len() - n;
                out(&left[from..]);
                left.truncate(from);
            }
        }
    }
    fn enter(&mut self, v: u32) {
        self.count += 1;
        self.index[v as usize] = self.count;
        self.low[v as usize] = self.count;
        self.on[v as usize] = true;
        self.stack.push(v);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn order_and_components() {
        let site = |callee| Site { call: Val(0), callee, again: false };
        // 0 -> 1 -> 2 -> 1, 0 -> 3; 3 takes the address of 0.
        let g = CallGraph {
            sites: vec![vec![site(1), site(3)], vec![site(2)], vec![site(1)], vec![]],
            refs: vec![vec![], vec![], vec![], vec![0]],
            ..Default::default()
        };
        let (order, scc) = g.bottom_up_order();
        assert_eq!(order, [2, 1, 3, 0]);
        assert_eq!(scc, [2, 0, 0, 1]);
    }
}
