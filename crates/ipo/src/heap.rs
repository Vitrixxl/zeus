//! Small blocks of memory that never leave a function go on the stack instead of the heap.
use zeus_ir::util::Map;
use zeus_ir::*;
use zeus_opt::fwd::Fwd;

/// Largest block, and most bytes moved per function.
const BLOCK: u64 = 256;
const TOTAL: u64 = 1024;

#[derive(PartialEq, Clone, Copy)]
enum Kind {
    Alloc,
    Zeroed,
    Free,
}

/// The library's own function of that name, not one the program defines.
fn kind(ctx: &Ctx, s: Sym) -> Option<Kind> {
    let y = ctx.sym(s);
    let SymKind::Func { sig, body: None, .. } = y.kind else { return None };
    let name = ctx.bytes(y.name);
    // Called everywhere: look at the start before comparing names.
    let k = match *name.first()? {
        b'm' if name == b"malloc" => Kind::Alloc,
        b'c' if name == b"calloc" => Kind::Zeroed,
        b'f' if name == b"free" => Kind::Free,
        b'_' => match name {
            b"_Znwm" | b"_Znam" => Kind::Alloc,
            b"_ZdlPv" | b"_ZdaPv" | b"_ZdlPvm" | b"_ZdaPvm" => Kind::Free,
            _ if name.ends_with(b"___rust_alloc") => Kind::Alloc,
            _ if name.ends_with(b"___rust_alloc_zeroed") => Kind::Zeroed,
            _ if name.ends_with(b"___rust_dealloc") => Kind::Free,
            _ => return None,
        },
        _ => return None,
    };
    let sig = ctx.get_sig(sig);
    let ok = if k == Kind::Free { sig.params.first() == Some(&Ty::PTR) && sig.ret.is_void() } else { sig.ret.is_ptr() };
    ok.then_some(k)
}

/// Size of a block and its alignment (log2), when both are constants.
fn request(ctx: &Ctx, f: &Func, v: Val) -> Option<(u64, u8, bool)> {
    let i = f.inst(v);
    if !matches!(i.op, Op::Call | Op::Invoke) || i.call_attrs().has(FnAttr::NOBUILTIN) || i.flags.has(Fl::MUSTTAIL) {
        return None;
    }
    let s = f.callee_sym(v)?;
    let k = kind(ctx, s)?;
    let zeroed = k == Kind::Zeroed;
    let arg = |n: usize| f.args(v).get(n).and_then(|&a| f.as_iconst(a));
    let rust = ctx.name(s).ends_with(b"_alloc") || ctx.name(s).ends_with(b"_alloc_zeroed");
    let (size, align) = match k {
        Kind::Free => return None,
        _ if rust => (arg(0)?, arg(1).filter(|a| a.is_power_of_two())?.trailing_zeros().max(3) as u8),
        Kind::Zeroed => (arg(0)?.checked_mul(arg(1)?)?, 4),
        Kind::Alloc => (arg(0)?, 4),
    };
    (size <= BLOCK && align <= 6).then_some((size.max(1), align, zeroed))
}

/// True if something moved to the stack.
pub fn run(ctx: &Ctx, f: &mut Func) -> bool {
    if f.attrs.any(FnAttr::OPTNONE | FnAttr::RETURNS_TWICE) {
        return false;
    }
    let mut blocks: Vec<(Val, u64, u8, bool)> = Vec::new();
    for &b in &f.layout {
        for v in f.block_insts(b) {
            if let Some((size, align, zeroed)) = request(ctx, f, v) {
                blocks.push((v, size, align, zeroed));
            }
        }
    }
    if blocks.is_empty() {
        return false;
    }
    // Which block each pointer leads to. Definitions come before uses in reverse postorder, as no phi is followed.
    let cfg = Cfg::new(f);
    let mut of: Map<Val, u32> = blocks.iter().enumerate().map(|(k, b)| (b.0, k as u32)).collect();
    let mut lost = vec![false; blocks.len()];
    let mut frees: Vec<(Val, u32)> = Vec::new();
    for &b in &cfg.rpo {
        for v in f.block_insts(b) {
            let i = *f.inst(v);
            let mut slot = 0;
            let mut derived = None;
            f.each_operand(v, |o| {
                slot += 1;
                let Some(&k) = of.get(&o) else { return };
                let fine = match i.op {
                    Op::Gep | Op::Freeze => {
                        derived = Some(k);
                        slot == 1
                    }
                    Op::Load | Op::MemCpy | Op::MemMove | Op::MemSet => true,
                    Op::Store => slot == 2,
                    Op::ICmp => f.as_iconst(i.va()) == Some(0) || f.as_iconst(i.vb()) == Some(0),
                    Op::Intrin => matches!(
                        Intrinsic::from(i.sub),
                        Intrinsic::LifetimeStart | Intrinsic::LifetimeEnd | Intrinsic::Assume | Intrinsic::Prefetch
                    ),
                    Op::Call | Op::Invoke if slot >= 2 => {
                        if o == blocks[k as usize].0 && slot == 2 && f.callee_sym(v).and_then(|s| kind(ctx, s)) == Some(Kind::Free) {
                            frees.push((v, k));
                            true
                        } else {
                            // Whoever gets it must neither keep it nor free it.
                            let p = ctx.get_sig(SigId(i.c)).attr(slot - 2).attrs;
                            let reads = p.any(ParamAttr::READONLY | ParamAttr::READNONE | ParamAttr::NOFREE);
                            p.has(ParamAttr::BYVAL) || p.has(ParamAttr::NOCAPTURE) && reads
                        }
                    }
                    _ => false,
                };
                lost[k as usize] |= !fine;
            });
            if let Some(k) = derived {
                of.insert(v, k);
            }
        }
    }
    let mut left = TOTAL;
    let mut fwd = Fwd::default();
    for (k, &(v, size, align, zeroed)) in blocks.iter().enumerate() {
        if lost[k] || size > left || !cfg.reachable(f.block_of(v)) {
            lost[k] = true;
            continue;
        }
        left -= size;
        let at = f.first(f.entry());
        let slot = f.insert_before(at, Inst { sub: align as u16, ..Inst::new(Op::Alloca, Ty::PTR, size as u32, 0, Ty::I8.0) });
        let a = f.add_extra_vals(&[slot]);
        f.insert_before(v, Inst { sub: Intrinsic::LifetimeStart as u16, ..Inst::new(Op::Intrin, Ty::VOID, a, 1, 0) });
        if zeroed {
            let (zero, n) = (f.iconst(Ty::I8, 0), f.iconst(Ty::I64, size));
            f.insert_before(v, Inst { sub: align as u16, ..Inst::new(Op::MemSet, Ty::VOID, slot.0, zero.0, n.0) });
        }
        fwd.set(v, slot);
        drop_call(f, v);
    }
    for (v, k) in frees {
        if !lost[k as usize] {
            drop_call(f, v);
        }
    }
    let any = !fwd.is_empty();
    fwd.apply(f);
    any
}

/// Removes a call; an invoke goes on to its normal destination.
fn drop_call(f: &mut Func, v: Val) {
    if f.op(v) == Op::Invoke {
        let [normal, unwind] = f.invoke_targets(v);
        let b = f.block_of(v);
        f.insert_before(v, Inst::br(normal));
        f.remove_phi_pred(unwind, b, true);
    }
    f.remove(v);
}
