//! Profiles: counts how often each branch is taken and where indirect calls go, and gives it back to the next compilation.
//!
//! An instrumented program appends one record to `zeus.prof` (or `$ZEUS_PROFILE`, or `$LLVM_PROFILE_FILE`, which build systems made for
//! clang set; `%p` in a name is the number of the process, `%m` that of the program) when it exits: the [`MAGIC`], the size of the
//! record, the number of functions, then for each one: hash of its name, hash of its control flow, address, number of counters
//! and of indirect calls (32 bits each), counters, and [`TARGETS`] (address, count) pairs and one count of the others for each
//! indirect call.
use crate::{calls, par};
use zeus_ir::util::{Map, mix};
use zeus_ir::*;

const MAGIC: u64 = u64::from_le_bytes(*b"ZEUSPRF1");
/// Targets kept for each indirect call.
const TARGETS: usize = 4;
const SITE: usize = 8 * (2 * TARGETS + 1);

/// An edge of the control flow; `u32::MAX` stands for the outside, before the entry and after the last block.
#[derive(Copy, Clone, Debug, PartialEq)]
struct Edge {
    from: u32,
    to: u32,
    counted: bool,
}
const OUT: u32 = u32::MAX;

/// Edges of a function, some of which get a counter; the others follow from them.
struct Plan {
    edges: Vec<Edge>,
    hash: u64,
    /// Calls through a pointer, in layout order.
    calls: Vec<Val>,
}

fn plan(ctx: &Ctx, f: &Func) -> Option<Plan> {
    if f.attrs.any(FnAttr::NAKED) || f.layout.iter().any(|&b| f.op(f.term(b)) == Op::IndirectBr) {
        return None;
    }
    let cfg = Cfg::new(f);
    let freq = Freq::new(ctx, f, &cfg, &Loops::new(&cfg, &Dom::new(&cfg)));
    let mut edges = vec![(f32::MAX, Edge { from: OUT, to: f.entry().0, counted: false })];
    let mut hash = 0u64;
    for &b in &cfg.rpo {
        let succs = cfg.succs(b);
        hash = mix(hash, succs.len() as u64);
        if succs.is_empty() {
            edges.push((freq.of(b), Edge { from: b.0, to: OUT, counted: false }));
        }
        let invoke = f.op(f.term(b)) == Op::Invoke;
        for (i, &s) in succs.iter().enumerate() {
            hash = mix(hash, cfg.order[s.ix()] as u64);
            let new = Edge { from: b.0, to: s.0, counted: false };
            // Two edges to the same block are one: the counter goes in the middle and cannot tell them apart.
            if succs[..i].contains(&s) {
                continue;
            }
            let w = if invoke && i == 1 { f32::MAX } else { freq.of(b) * freq.prob(&cfg, b, i) };
            edges.push((w, new));
        }
    }
    let mut calls = Vec::new();
    for &b in &cfg.rpo {
        for v in f.block_insts(b) {
            if matches!(f.op(v), Op::Call | Op::Invoke) && !f.op(f.callee(v)).is_const() && !f.inst(v).flags.has(Fl::MUSTTAIL) {
                calls.push(v);
            }
        }
    }
    hash = mix(hash, calls.len() as u64);
    // The heaviest edges make a tree; only those that close a cycle need counting.
    let mut order: Vec<u32> = (0..edges.len() as u32).collect();
    order.sort_by(|&a, &b| edges[b as usize].0.total_cmp(&edges[a as usize].0).then(a.cmp(&b)));
    let n = f.blocks.len();
    let mut up: Vec<u32> = (0..=n as u32).collect();
    fn find(up: &mut [u32], mut x: u32) -> u32 {
        while up[x as usize] != x {
            up[x as usize] = up[up[x as usize] as usize];
            x = up[x as usize];
        }
        x
    }
    for e in order {
        let e = &mut edges[e as usize].1;
        let node = |b: u32| if b == OUT { n as u32 } else { b };
        let (a, b) = (find(&mut up, node(e.from)), find(&mut up, node(e.to)));
        if a == b { e.counted = true } else { up[a as usize] = b }
    }
    Some(Plan { edges: edges.into_iter().map(|e| e.1).collect(), hash: hash ^ hash >> 32, calls })
}

/// Names a function across compilations. Local ones need the name of their file.
fn name_hash(ctx: &Ctx, s: Sym) -> u64 {
    let y = ctx.sym(s);
    let mut h = 0;
    let mut add = |b: &[u8]| b.iter().for_each(|&c| h = mix(h, c as u64 + 1));
    if y.linkage.is_local() {
        add(ctx.bytes(ctx.source_name));
    }
    add(ctx.bytes(y.name));
    h ^ h >> 32
}

/// Adds the counters, and the code that writes them at exit. `path` is used when no variable of the environment gives one.
pub fn instrument(m: &mut Module, path: &str) {
    let threads = par::threads();
    let ctx = &m.ctx;
    let plans: Vec<Option<Plan>> = par::map(&mut m.funcs, threads, |f| f.insts.len(), |_, f, _: &mut ()| {
        if ctx.sym(f.sym).linkage == Linkage::AvailableExternally { None } else { plan(ctx, f) }
    });
    // Lay out the record.
    let mut data: Vec<u8> = Vec::new();
    let mut relocs: Vec<DataReloc> = Vec::new();
    let word = |d: &mut Vec<u8>, w: u64| d.extend_from_slice(&w.to_le_bytes());
    word(&mut data, MAGIC);
    word(&mut data, 0);
    word(&mut data, plans.iter().flatten().count() as u64);
    let mut at: Vec<(usize, usize)> = Vec::new();
    for (f, p) in m.funcs.iter().zip(&plans) {
        let Some(p) = p else {
            at.push((0, 0));
            continue;
        };
        let counters = p.edges.iter().filter(|e| e.counted).count();
        word(&mut data, name_hash(&m.ctx, f.sym));
        word(&mut data, p.hash);
        relocs.push(DataReloc { at: data.len() as u64, sym: f.sym, addend: 0, kind: DataRelocKind::Abs64 });
        word(&mut data, 0);
        word(&mut data, counters as u64 | (p.calls.len() as u64) << 32);
        let first = data.len();
        at.push((first, first + 8 * counters));
        data.resize(first + 8 * counters + SITE * p.calls.len(), 0);
    }
    let size = data.len() as u64;
    data[8..16].copy_from_slice(&size.to_le_bytes());
    let blob = variable(&mut m.ctx, b"__zeus_prof_data", &data, &relocs, false, 3);
    let hit = icall_helper(m);
    par::map(&mut m.funcs, threads, |f| f.insts.len(), |k, f, _: &mut ()| {
        if let Some(Some(p)) = plans.get(k) {
            add_counters(f, p, blob, hit, at[k]);
        }
    });
    let program = data.chunks_exact(8).fold(size, |h, w| mix(h, u64::from_le_bytes(w.try_into().unwrap())));
    let dump = dump_function(m, blob, size, path, (program ^ program >> 32) as u32 >> 1);
    m.ctx.dtors.push((65535, dump, None));
}

fn variable(ctx: &mut Ctx, name: &[u8], bytes: &[u8], relocs: &[DataReloc], constant: bool, align: u8) -> Sym {
    let name = ctx.str(name);
    let off = ctx.data.len();
    ctx.data.extend_from_slice(bytes);
    let a = ctx.relocs.len() as u32;
    ctx.relocs.extend_from_slice(relocs);
    let init = Init::Bytes { off, relocs: (a, ctx.relocs.len() as u32) };
    let mut s = Symbol::new(name, SymKind::Data { size: bytes.len() as u64, init, constant });
    (s.linkage, s.dso_local, s.align) = (Linkage::Internal, true, align);
    ctx.add_sym(s)
}

fn new_function(m: &mut Module, name: &[u8], params: &[Ty]) -> (Sym, Func) {
    let sig = m.ctx.sig(Sig { ret: Ty::VOID, params: params.into(), ..Default::default() });
    let name = m.ctx.str(name);
    let attrs = FnAttr::NOUNWIND | FnAttr::NOINLINE | FnAttr::COLD | FnAttr::UWTABLE;
    let mut s = Symbol::new(name, SymKind::Func { sig, body: Some(m.funcs.len() as u32), attrs });
    (s.linkage, s.dso_local) = (Linkage::Internal, true);
    let sym = m.ctx.add_sym(s);
    let mut f = Func::new(&m.ctx, sym, sig);
    f.attrs = attrs;
    (sym, f)
}

const WORD: Mem = Mem::plain(3);

/// `*p += 1`, before `at`.
fn bump(f: &mut Func, at: Val, p: Val) {
    let n = f.insert_before(at, Inst::load(Ty::I64, p, WORD));
    let one = f.iconst(Ty::I64, 1);
    let n = f.insert_before(at, Inst::bin(Op::Add, Ty::I64, n, one));
    f.insert_before(at, Inst::store(n, p, WORD));
}

/// `hit(site, target)`: finds the target among those of the site, or a free place, or counts it with the others.
fn icall_helper(m: &mut Module) -> (Sym, SigId) {
    let (sym, mut f) = new_function(m, b"__zeus_prof_icall", &[Ty::PTR, Ty::PTR]);
    f.attrs = f.attrs.without(FnAttr::COLD);
    let (site, target) = (Val(0), Val(1));
    let null = f.iconst(Ty::PTR, 0);
    let mut b = f.add_block();
    for k in 0..TARGETS as i32 {
        let [found, free, take, next] = std::array::from_fn(|_| f.add_block());
        let p = f.push(b, Inst::offset(site, 16 * k));
        let t = f.push(b, Inst::load(Ty::PTR, p, WORD));
        let c = f.push(b, Inst::icmp(IPred::Eq, t, target));
        f.push(b, Inst::cond_br(c, found, free));
        let c = f.push(free, Inst::icmp(IPred::Eq, t, null));
        f.push(free, Inst::cond_br(c, take, next));
        f.push(take, Inst::store(target, p, WORD));
        f.push(take, Inst::br(found));
        let end = f.push(found, Inst::ret(Val::NONE));
        let n = f.insert_before(end, Inst::offset(site, 16 * k + 8));
        bump(&mut f, end, n);
        b = next;
    }
    let end = f.push(b, Inst::ret(Val::NONE));
    let n = f.insert_before(end, Inst::offset(site, 16 * TARGETS as i32));
    bump(&mut f, end, n);
    let sig = f.sig;
    m.funcs.push(f);
    (sym, sig)
}

/// Finds or declares a function of the C library. Gives its symbol and the signature to call it with.
fn libc(m: &mut Module, name: &[u8], ret: Ty, params: &[Ty], vararg: bool) -> (Sym, SigId) {
    let sig = m.ctx.sig(Sig { ret, params: params.into(), vararg, ..Default::default() });
    if let Some(i) = m.ctx.syms.iter().position(|s| m.ctx.bytes(s.name) == name && !s.linkage.is_local()) {
        return (Sym(i as u32), sig);
    }
    let name = m.ctx.str(name);
    (m.ctx.add_sym(Symbol::new(name, SymKind::Func { sig, body: None, attrs: FnAttr::NOUNWIND })), sig)
}

fn alloca(size: u32) -> Inst {
    Inst { sub: 4, ..Inst::new(Op::Alloca, Ty::PTR, size, 0, Ty::I8.0) }
}

/// Longest name of a profile, once written out.
const NAME: i32 = 4096;

fn dump_function(m: &mut Module, blob: Sym, size: u64, path: &str, program: u32) -> Sym {
    let getenv = libc(m, b"getenv", Ty::PTR, &[Ty::PTR], false);
    let getpid = libc(m, b"getpid", Ty::I32, &[], false);
    let snprintf = libc(m, b"snprintf", Ty::I32, &[Ty::PTR, Ty::I64, Ty::PTR], true);
    let open = libc(m, b"open", Ty::I32, &[Ty::PTR, Ty::I32], true);
    let write = libc(m, b"write", Ty::I64, &[Ty::I32, Ty::PTR, Ty::I64], false);
    let close = libc(m, b"close", Ty::I32, &[Ty::I32], false);
    let ours = variable(&mut m.ctx, b"__zeus_prof_env", b"ZEUS_PROFILE\0", &[], true, 0);
    let llvm = variable(&mut m.ctx, b"__zeus_prof_env_llvm", b"LLVM_PROFILE_FILE\0", &[], true, 0);
    let number = variable(&mut m.ctx, b"__zeus_prof_number", b"%d\0", &[], true, 0);
    let file = variable(&mut m.ctx, b"__zeus_prof_path", format!("{path}\0").as_bytes(), &[], true, 0);
    let (sym, mut f) = new_function(m, b"__zeus_prof_dump", &[]);
    let [start, next, mark, digit, mark_digit, pid, copy, step, name, put, end] = std::array::from_fn(|_| f.add_block());
    let call = |f: &mut Func, b: Block, (s, sig): (Sym, SigId), ret: Ty, args: &[Val]| {
        let mut run = vec![f.sym_addr(s, 0)];
        run.extend_from_slice(args);
        let a = f.add_extra_vals(&run);
        f.push(b, Inst::new(Op::Call, ret, a, args.len() as u32, sig.0))
    };
    let byte = Mem::plain(0);
    let [ours, llvm, number, file, blob] = [ours, llvm, number, file, blob].map(|s| f.sym_addr(s, 0));
    let null = f.iconst(Ty::PTR, 0);
    let (zero, one) = (f.iconst(Ty::I64, 0), f.iconst(Ty::I64, 1));

    // The name, or the pattern of one.
    let buf = f.push(start, alloca(NAME as u32 + 32));
    let (i, j) = (f.push(start, alloca(8)), f.push(start, alloca(8)));
    let a = call(&mut f, start, getenv, Ty::PTR, &[ours]);
    let b = call(&mut f, start, getenv, Ty::PTR, &[llvm]);
    let c = f.push(start, Inst::icmp(IPred::Eq, b, null));
    let b = f.push(start, Inst::select(Ty::PTR, c, file, b));
    let c = f.push(start, Inst::icmp(IPred::Eq, a, null));
    let from = f.push(start, Inst::select(Ty::PTR, c, b, a));
    f.push(start, Inst::store(zero, i, WORD));
    f.push(start, Inst::store(zero, j, WORD));
    f.push(start, Inst::br(next));

    // Character by character: `%p`, `%m`, and `%4m`, which shares files between processes: ours are always shared.
    let is = |f: &mut Func, b: Block, c: Val, k: u8| {
        let k = f.iconst(Ty::I8, k as u64);
        f.push(b, Inst::icmp(IPred::Eq, c, k))
    };
    let at = f.push(next, Inst::load(Ty::I64, i, WORD));
    let p = f.push(next, Inst::gep(from, at, 1, 0));
    let ch = f.push(next, Inst::load(Ty::I8, p, byte));
    let [ends, marks] = [0, b'%'].map(|k| is(&mut f, next, ch, k));
    let to = f.push(next, Inst::load(Ty::I64, j, WORD));
    let most = f.iconst(Ty::I64, NAME as u64);
    let full = f.push(next, Inst::icmp(IPred::Uge, to, most));
    let ends = f.push(next, Inst::bin(Op::Or, Ty::I1, ends, full));
    let more = f.add_block();
    f.push(next, Inst::cond_br(ends, name, more));
    f.push(more, Inst::cond_br(marks, mark, copy));

    let q = f.push(mark, Inst::offset(p, 1));
    let k = f.push(mark, Inst::load(Ty::I8, q, byte));
    let [is_p, is_m] = [b'p', b'm'].map(|x| is(&mut f, mark, k, x));
    let known = f.push(mark, Inst::bin(Op::Or, Ty::I1, is_p, is_m));
    f.push(mark, Inst::cond_br(known, pid, digit));
    let (low, nine) = (f.iconst(Ty::I8, b'1' as u64), f.iconst(Ty::I8, 9));
    let d = f.push(digit, Inst::bin(Op::Sub, Ty::I8, k, low));
    let d = f.push(digit, Inst::icmp(IPred::Ult, d, nine));
    f.push(digit, Inst::cond_br(d, mark_digit, copy));
    let q = f.push(mark_digit, Inst::offset(p, 2));
    let k = f.push(mark_digit, Inst::load(Ty::I8, q, byte));
    let c = is(&mut f, mark_digit, k, b'm');
    f.push(mark_digit, Inst::cond_br(c, pid, copy));

    let two = f.iconst(Ty::I64, 2);
    let three = f.iconst(Ty::I64, 3);
    let skip = f.phi(Ty::I64, &[(two, mark), (three, mark_digit)]);
    let skip = f.push(pid, skip);
    let no = f.iconst(Ty::I1, 0);
    let process = f.phi(Ty::I1, &[(is_p, mark), (no, mark_digit)]);
    let process = f.push(pid, process);
    let id = call(&mut f, pid, getpid, Ty::I32, &[]);
    let program = f.iconst(Ty::I32, program as u64);
    let id = f.push(pid, Inst::select(Ty::I32, process, id, program));
    let place = f.push(pid, Inst::gep(buf, to, 1, 0));
    let room = f.iconst(Ty::I64, 32);
    let n = call(&mut f, pid, snprintf, Ty::I32, &[place, room, number, id]);
    let n = f.push(pid, Inst::un(Op::SExt, Ty::I64, n));
    f.push(pid, Inst::br(step));

    let place = f.push(copy, Inst::gep(buf, to, 1, 0));
    f.push(copy, Inst::store(ch, place, byte));
    f.push(copy, Inst::br(step));

    let read = f.phi(Ty::I64, &[(skip, pid), (one, copy)]);
    let read = f.push(step, read);
    let wrote = f.phi(Ty::I64, &[(n, pid), (one, copy)]);
    let wrote = f.push(step, wrote);
    let at = f.push(step, Inst::bin(Op::Add, Ty::I64, at, read));
    let to = f.push(step, Inst::bin(Op::Add, Ty::I64, to, wrote));
    f.push(step, Inst::store(at, i, WORD));
    f.push(step, Inst::store(to, j, WORD));
    f.push(step, Inst::br(next));

    let to = f.push(name, Inst::load(Ty::I64, j, WORD));
    let place = f.push(name, Inst::gep(buf, to, 1, 0));
    let nul = f.iconst(Ty::I8, 0);
    f.push(name, Inst::store(nul, place, byte));
    // O_WRONLY | O_CREAT | O_APPEND, rw-r--r--: one write appends one record whole.
    let (flags, mode) = (f.iconst(Ty::I32, 0o2101), f.iconst(Ty::I32, 0o644));
    let fd = call(&mut f, name, open, Ty::I32, &[buf, flags, mode]);
    let none = f.iconst(Ty::I32, 0);
    let c = f.push(name, Inst::icmp(IPred::Slt, fd, none));
    f.push(name, Inst::cond_br(c, end, put));
    let n = f.iconst(Ty::I64, size);
    call(&mut f, put, write, Ty::I64, &[fd, blob, n]);
    call(&mut f, put, close, Ty::I32, &[fd]);
    f.push(put, Inst::br(end));
    f.push(end, Inst::ret(Val::NONE));
    m.funcs.push(f);
    sym
}

fn add_counters(f: &mut Func, p: &Plan, blob: Sym, hit: (Sym, SigId), (counters, sites): (usize, usize)) {
    // Indirect calls first: their place is still theirs.
    for (k, &v) in p.calls.iter().enumerate() {
        let (site, to) = (f.sym_addr(blob, (sites + k * SITE) as i64), f.callee(v));
        let callee = f.sym_addr(hit.0, 0);
        let a = f.add_extra_vals(&[callee, site, to]);
        f.insert_before(v, Inst { sub: FnAttr::NOUNWIND.0 as u16, ..Inst::new(Op::Call, Ty::VOID, a, 2, hit.1.0) });
    }
    let cfg = Cfg::new(f);
    for (k, e) in p.edges.iter().filter(|e| e.counted).enumerate() {
        let at = if e.from == OUT {
            f.first_non_phi(Block(e.to))
        } else {
            let from = Block(e.from);
            let one = cfg.succs(from).iter().all(|s| s.0 == e.to);
            if e.to == OUT || one && f.op(f.term(from)) != Op::Invoke {
                f.term(from)
            } else if cfg.preds(Block(e.to)).iter().all(|&p| p == from) {
                f.first_non_phi(Block(e.to))
            } else {
                split_edge(f, from, Block(e.to))
            }
        };
        let c = f.sym_addr(blob, (counters + 8 * k) as i64);
        bump(f, at, c);
    }
}

/// A new block on every edge between two blocks; gives its branch.
fn split_edge(f: &mut Func, from: Block, to: Block) -> Val {
    let b = f.new_block();
    let at = f.layout.iter().position(|&x| x == from).expect("a live block");
    f.layout.insert(at + 1, b);
    f.map_succs(f.term(from), |s| if s == to { b } else { s });
    let br = f.push(b, Inst::br(to));
    // Several edges became one: a single entry is left in each phi.
    let mut v = f.first(to);
    while v.is_some() && f.op(v) == Op::Phi {
        let pairs: Vec<(Val, Block)> = f.phi_pairs(v).collect();
        let mut seen = false;
        let pairs: Vec<(Val, Block)> = (pairs.into_iter())
            .filter_map(|(x, p)| if p != from { Some((x, p)) } else if std::mem::replace(&mut seen, true) { None } else { Some((x, b)) })
            .collect();
        let phi = f.phi(f.ty(v), &pairs);
        *f.inst_mut(v) = phi;
        v = f.next(v);
    }
    br
}

/// What the runs of an instrumented program measured.
#[derive(Default, Debug)]
pub struct Profile {
    funcs: Map<(u64, u64), Counts>,
    /// Functions seen, whatever their control flow was.
    names: Map<u64, u64>,
}

#[derive(Default, Debug)]
struct Counts {
    counters: Vec<u64>,
    /// By indirect call: (hash of the name of the target, count), and all calls together.
    calls: Vec<(Vec<(u64, u64)>, u64)>,
}

impl Profile {
    /// Reads a file made of one or several records.
    pub fn read(data: &[u8]) -> Result<Profile, String> {
        let mut p = Profile::default();
        let mut rest = data;
        while !rest.is_empty() {
            let word = |at: usize| -> Result<u64, String> {
                let b = rest.get(at..at + 8).ok_or("profile: record cut short")?;
                Ok(u64::from_le_bytes(b.try_into().unwrap()))
            };
            if word(0)? != MAGIC {
                return Err("profile: not a zeus profile".into());
            }
            let size = word(8)? as usize;
            if size < 24 || size > rest.len() {
                return Err("profile: record cut short".into());
            }
            // Where functions were in memory during this run.
            let n = word(16)? as usize;
            let mut heads = Vec::new();
            let mut at = 24;
            let mut address: Map<u64, u64> = Map::default();
            for _ in 0..n {
                let counts = word(at + 24)?;
                let (counters, calls) = (counts as u32 as usize, (counts >> 32) as usize);
                heads.push((at, counters, calls));
                address.insert(word(at + 16)?, word(at)?);
                at = (at + 32).saturating_add(8 * counters + SITE * calls);
            }
            if at > size {
                return Err("profile: record cut short".into());
            }
            for (at, counters, calls) in heads {
                let (name, hash) = (word(at)?, word(at + 8)?);
                p.names.insert(name, hash);
                let f = p.funcs.entry((name, hash)).or_default();
                f.counters.resize(counters.max(f.counters.len()), 0);
                f.calls.resize_with(calls.max(f.calls.len()), Default::default);
                for (k, c) in f.counters.iter_mut().take(counters).enumerate() {
                    *c = c.saturating_add(word(at + 32 + 8 * k)?);
                }
                for (k, (list, total)) in f.calls.iter_mut().take(calls).enumerate() {
                    let base = at + 32 + 8 * counters + SITE * k;
                    *total = total.saturating_add(word(base + 16 * TARGETS)?);
                    for t in 0..TARGETS {
                        let (to, count) = (word(base + 16 * t)?, word(base + 16 * t + 8)?);
                        *total = total.saturating_add(count);
                        let Some(&to) = address.get(&to) else { continue };
                        match list.iter_mut().find(|x| x.0 == to) {
                            Some(x) => x.1 = x.1.saturating_add(count),
                            None if count > 0 => list.push((to, count)),
                            None => {}
                        }
                    }
                    list.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(&b.0)));
                }
            }
            rest = &rest[size..];
        }
        Ok(p)
    }
}

/// Whether a file is one of our profiles.
pub fn is_profile(data: &[u8]) -> bool {
    data.starts_with(&MAGIC.to_le_bytes())
}

/// One profile for several, or for one of many runs: the runs of one program become one record, their counts added.
pub fn merge(files: &[&[u8]]) -> Result<Vec<u8>, String> {
    let word = |b: &[u8], at: usize| -> Result<u64, String> {
        let w = b.get(at..at + 8).ok_or("profile: record cut short")?;
        Ok(u64::from_le_bytes(w.try_into().unwrap()))
    };
    let mut records: Vec<Vec<u8>> = Vec::new();
    // By what does not change from a run to the next: the functions, their control flow, their numbers of counters.
    let mut known: Map<u64, usize> = Map::default();
    for file in files {
        let mut rest = *file;
        while !rest.is_empty() {
            let size = word(rest, 8)? as usize;
            if word(rest, 0)? != MAGIC || size < 24 || size > rest.len() {
                return Err("profile: not a zeus profile, or cut short".into());
            }
            let (new, after) = rest.split_at(size);
            rest = after;
            // (start, counters, calls) of each function.
            let mut heads = Vec::new();
            let (mut at, mut shape) = (24usize, size as u64);
            for _ in 0..word(new, 16)? {
                let counts = word(new, at.saturating_add(24))?;
                let (counters, calls) = (counts as u32 as usize, (counts >> 32) as usize);
                shape = mix(mix(mix(shape, word(new, at)?), word(new, at + 8)?), counts);
                heads.push((at, counters, calls));
                at = (at + 32).saturating_add(8 * counters + SITE * calls);
            }
            if at > size {
                return Err("profile: record cut short".into());
            }
            let Some(&sum) = known.get(&shape) else {
                known.insert(shape, records.len());
                records.push(new.to_vec());
                continue;
            };
            let sum = &mut records[sum];
            // Programs are loaded at another place each time: a target is moved to where the first run had it.
            let places: Map<u64, usize> = heads.iter().enumerate().map(|(k, h)| (word(new, h.0 + 16).unwrap_or(0), k)).collect();
            let put = |b: &mut [u8], at: usize, v: u64| b[at..at + 8].copy_from_slice(&v.to_le_bytes());
            for &(at, counters, calls) in &heads {
                for c in (0..counters).map(|k| at + 32 + 8 * k) {
                    let v = word(sum, c)?.saturating_add(word(new, c)?);
                    put(sum, c, v);
                }
                for site in (0..calls).map(|k| at + 32 + 8 * counters + SITE * k) {
                    let mut others = word(sum, site + 16 * TARGETS)?.saturating_add(word(new, site + 16 * TARGETS)?);
                    let mut list: Vec<(u64, u64)> = Vec::with_capacity(2 * TARGETS);
                    for t in 0..TARGETS {
                        list.push((word(sum, site + 16 * t)?, word(sum, site + 16 * t + 8)?));
                    }
                    for t in 0..TARGETS {
                        let (to, count) = (word(new, site + 16 * t)?, word(new, site + 16 * t + 8)?);
                        match places.get(&to) {
                            Some(&k) if count > 0 => {
                                let to = word(sum, heads[k].0 + 16)?;
                                match list.iter_mut().find(|x| x.0 == to) {
                                    Some(x) => x.1 = x.1.saturating_add(count),
                                    None => list.push((to, count)),
                                }
                            }
                            _ => others = others.saturating_add(count),
                        }
                    }
                    list.retain(|x| x.1 > 0);
                    list.sort_by(|a, b| b.1.cmp(&a.1).then(a.0.cmp(&b.0)));
                    others = list.iter().skip(TARGETS).fold(others, |n, x| n.saturating_add(x.1));
                    list.resize(TARGETS, (0, 0));
                    for (t, (to, count)) in list.into_iter().enumerate() {
                        put(sum, site + 16 * t, to);
                        put(sum, site + 16 * t + 8, count);
                    }
                    put(sum, site + 16 * TARGETS, others);
                }
            }
        }
    }
    Ok(records.concat())
}

/// What [`apply`] did.
#[derive(Default, Debug, Clone, Copy, PartialEq)]
pub struct Applied {
    pub matched: usize,
    /// Functions whose code changed since the profile was made.
    pub stale: usize,
    pub promoted: usize,
    /// A block that ran this often is hot.
    pub hot_count: u64,
}

/// Writes the counts on functions and branches, marks hot and cold functions, and tests for the usual target of indirect calls.
pub fn apply(m: &mut Module, p: &Profile) -> Applied {
    let threads = par::threads();
    let ctx = &m.ctx;
    let mut by_name: Map<u64, Sym> = Map::default();
    for (i, s) in ctx.syms.iter().enumerate() {
        if matches!(s.kind, SymKind::Func { .. }) {
            by_name.insert(name_hash(ctx, Sym(i as u32)), Sym(i as u32));
        }
    }
    let done = par::map(&mut m.funcs, threads, |f| f.insts.len(), |_, f, _: &mut ()| {
        let name = name_hash(ctx, f.sym);
        let Some(plan) = plan(ctx, f) else { return (0, 0, 0) };
        let Some(c) = p.funcs.get(&(name, plan.hash)).filter(|c| c.counters.len() == plan.edges.iter().filter(|e| e.counted).count()) else {
            return (0, p.names.contains_key(&name) as usize, 0);
        };
        solve(f, &plan, c);
        let mut promoted = 0;
        for (&v, (targets, total)) in plan.calls.iter().zip(&c.calls) {
            promoted += promote(ctx, f, v, targets, *total, &by_name);
        }
        (1, 0, promoted)
    });
    let mut r = Applied::default();
    for d in done {
        (r.matched, r.stale, r.promoted) = (r.matched + d.0, r.stale + d.1, r.promoted + d.2);
    }
    r.hot_count = hot_count(m);
    for f in &mut m.funcs {
        let Some(n) = f.entry_count else { continue };
        let most = f.counts.iter().copied().max().unwrap_or(n);
        if most == 0 {
            f.attrs |= FnAttr::COLD;
        } else if most >= r.hot_count.max(1) {
            f.attrs = f.attrs.without(FnAttr::COLD).with(FnAttr::HOT);
        }
        if let SymKind::Func { attrs, .. } = &mut m.ctx.syms[f.sym.0 as usize].kind {
            *attrs = f.attrs;
        }
    }
    r
}

/// Runs of the least of the blocks that make 99 % of all that ran; 0 without a profile.
pub(crate) fn hot_count(m: &Module) -> u64 {
    let mut all: Vec<u64> = m.funcs.iter().flat_map(|f| f.layout.iter().filter_map(|b| f.counts.get(b.ix()))).copied().collect();
    all.sort_unstable_by(|a, b| b.cmp(a));
    let total: u128 = all.iter().map(|&n| n as u128).sum();
    let mut sum = 0u128;
    let hot = all.iter().find(|&&n| {
        sum += n as u128;
        sum * 100 >= total * 99
    });
    hot.copied().unwrap_or(0)
}

/// Finds the count of every edge from those that were counted: what comes into a block goes out of it.
fn solve(f: &mut Func, p: &Plan, c: &Counts) {
    let n = f.blocks.len();
    let node = |b: u32| if b == OUT { n } else { b as usize };
    let mut count: Vec<Option<i64>> = Vec::with_capacity(p.edges.len());
    let mut k = 0;
    for e in &p.edges {
        count.push(e.counted.then(|| {
            k += 1;
            c.counters[k - 1].min(i64::MAX as u64 >> 8) as i64
        }));
    }
    // For each node: the edges around it, how many are unknown, and what the known ones bring.
    let mut around: Vec<Vec<u32>> = vec![Vec::new(); n + 1];
    let mut unknown = vec![0u32; n + 1];
    let mut balance = vec![0i64; n + 1];
    for (i, e) in p.edges.iter().enumerate() {
        around[node(e.from)].push(i as u32);
        around[node(e.to)].push(i as u32);
        match count[i] {
            Some(x) => {
                balance[node(e.from)] -= x;
                balance[node(e.to)] += x;
            }
            None => {
                unknown[node(e.from)] += 1;
                unknown[node(e.to)] += 1;
            }
        }
    }
    // The unknown ones make a tree: take its leaves away one by one.
    let mut work: Vec<usize> = (0..=n).filter(|&x| unknown[x] == 1).collect();
    while let Some(x) = work.pop() {
        if unknown[x] != 1 {
            continue;
        }
        let i = *around[x].iter().find(|&&i| count[i as usize].is_none()).expect("one is unknown") as usize;
        let e = p.edges[i];
        let (a, b) = (node(e.from), node(e.to));
        // Never below zero: a run that stopped in the middle, or two threads, may leave the books uneven.
        let v = if a == x { balance[x] } else { -balance[x] }.max(0);
        count[i] = Some(v);
        balance[a] -= v;
        balance[b] += v;
        for y in [a, b] {
            unknown[y] -= 1;
            if unknown[y] == 1 {
                work.push(y);
            }
        }
    }
    f.counts = vec![0; n];
    for (e, c) in p.edges.iter().zip(&count) {
        let c = c.unwrap_or(0) as u64;
        if e.from == OUT {
            f.entry_count = Some(c);
        }
        if e.to != OUT {
            f.counts[e.to as usize] += c;
        }
    }
    let edge: Map<(u32, u32), u64> = p.edges.iter().zip(&count).map(|(e, c)| ((e.from, e.to), c.unwrap_or(0) as u64)).collect();
    for k in 0..f.layout.len() {
        let b = f.layout[k];
        let t = f.term(b);
        let i = *f.inst(t);
        if i.op == Op::CondBr && i.b != i.c {
            let taken = |to: u32| edge.get(&(b.0, to)).copied().unwrap_or(0);
            let w = weight(taken(i.b), taken(i.c));
            if w != 0 {
                f.inst_mut(t).sub = w;
            }
        }
    }
}

/// `if (p == target) target(...); else p(...);` for the targets that take a good part of the calls.
fn promote(ctx: &Ctx, f: &mut Func, v: Val, targets: &[(u64, u64)], mut total: u64, by_name: &Map<u64, Sym>) -> usize {
    let mut done = 0;
    for &(name, count) in targets.iter().take(2) {
        // A third of what is left at least, and enough runs to believe it.
        if count < 16 || count < total / 3 {
            break;
        }
        let Some(&s) = by_name.get(&name) else { break };
        let i = *f.inst(v);
        let Some((sig, _, _)) = calls::func_kind(ctx, s) else { break };
        if !calls::same_shape(ctx.get_sig(sig), ctx.get_sig(SigId(i.c))) {
            break;
        }
        guard(f, v, s, count, total);
        total -= count.min(total);
        done += 1;
    }
    done
}

fn guard(f: &mut Func, v: Val, s: Sym, count: u64, total: u64) {
    let home = f.block_of(v);
    let i = *f.inst(v);
    let at = f.layout.iter().position(|&b| b == home).expect("a live block");
    let other = f.split_block(v);
    let direct = f.new_block();
    f.layout.splice(at + 1..at + 1, [direct, other]);
    let n = f.counts.get(home.ix()).copied().unwrap_or(0);
    f.set_count(direct, count);
    f.set_count(other, total.saturating_sub(count));
    let target = f.sym_addr(s, 0);
    let callee = f.callee(v);
    let c = f.push(home, Inst::icmp(IPred::Eq, callee, target));
    f.push(home, Inst { sub: weight(count, total.saturating_sub(count)), ..Inst::cond_br(c, direct, other) });
    let nwords = i.b + 1 + if i.op == Op::Invoke { 2 } else { 0 };
    let mut run: Vec<u32> = f.extra[i.a as usize..(i.a + nwords) as usize].to_vec();
    run[0] = target.0;
    let a = f.add_extra(&run);
    let new = f.push(direct, Inst { a, ..i });
    // Both ways meet again right after.
    let meet = if i.op == Op::Invoke {
        let [normal, unwind] = f.invoke_targets(v);
        let meet = f.new_block();
        for (call, to) in [(v, meet), (new, meet)] {
            let w = (f.inst(call).a + 1 + i.b) as usize;
            f.extra[w] = to.0;
        }
        f.rename_phi_pred(normal, home, meet);
        let mut p = f.first(unwind);
        while p.is_some() && f.op(p) == Op::Phi {
            let pairs: Vec<(Val, Block)> = f.phi_pairs(p).collect();
            let pairs: Vec<_> = pairs.into_iter().flat_map(|(x, b)| if b == home { vec![(x, direct), (x, other)] } else { vec![(x, b)] }).collect();
            let phi = f.phi(f.ty(p), &pairs);
            *f.inst_mut(p) = phi;
            p = f.next(p);
        }
        f.push(meet, Inst::br(normal));
        meet
    } else {
        let meet = f.split_block(f.next(v));
        let mut succs = Vec::new();
        f.each_succ(f.term(meet), |s| succs.push(s));
        succs.sort_unstable();
        succs.dedup();
        succs.into_iter().for_each(|s| f.rename_phi_pred(s, home, meet));
        f.push(other, Inst::br(meet));
        f.push(direct, Inst::br(meet));
        meet
    };
    let at = f.layout.iter().position(|&b| b == other).unwrap();
    f.layout.insert(at + 1, meet);
    f.set_count(meet, n);
    if !i.ty.is_void() {
        // The call keeps its name for the result: it becomes the phi, and another value makes the call.
        let old = *f.inst(v);
        let at = f.next(v);
        f.unlink(v);
        let again = f.detached(old);
        match at {
            n if n.is_some() => f.place_before(n, again),
            _ => f.place_last(other, again),
        }
        let phi = f.phi(i.ty, &[(new, direct), (again, other)]);
        *f.inst_mut(v) = phi;
        let first = f.first(meet);
        f.place_before(first, v);
    }
}
