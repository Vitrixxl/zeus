//! Rounding (SSE4.1) and the count of bits (POPCNT) take one instruction on every processor of the last fifteen years, and a dozen or two with SSE2 alone,
//! one waiting for the other. Programs for any x86-64 test a flag, set when they start, and use the instruction when it is there. Both ways give
//! the same bits.
use crate::{Lg, rt, shape::Caps};
use zeus_ir::*;

/// Set to 1 before `main` if the processor has SSE4.1, SSE4.2 and POPCNT.
const FLAG: &[u8] = b"__zeus_v2";
const INIT: &[u8] = b"__zeus_v2_init";

/// What `f` would do better with a newer processor, by its own features.
fn wants(f: &Func, c: Caps, v: Val) -> bool {
    let i = f.inst(v);
    if i.op != Op::Intrin || f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE) {
        return false;
    }
    match Intrinsic::from(i.sub) {
        Intrinsic::Ctpop => !c.feat.has(Feat::POPCNT) && matches!(i.ty, Ty::I32 | Ty::I64) && !i.flags.has(Fl::EXACT),
        Intrinsic::Floor | Intrinsic::Ceil | Intrinsic::TruncF | Intrinsic::Rint | Intrinsic::NearbyInt | Intrinsic::RoundEven | Intrinsic::Round => {
            !c.sse41 && matches!(i.ty.scalar(), Ty::F32 | Ty::F64)
        }
        _ => false,
    }
}

/// Is there a count of bits in `f` to do with the flag? (Rounding has to be rewritten anyway.)
pub fn any(ctx: &Ctx, f: &Func, c: Caps) -> bool {
    has_flag(ctx) && f.layout.iter().any(|&b| f.block_insts(b).any(|v| f.op(v) == Op::Intrin && wants(f, c, v)))
}
fn has_flag(ctx: &Ctx) -> bool {
    ctx.runtime.get(rt::V2_FLAG).is_some_and(|r| ctx.name(r.0) == FLAG)
}

/// Adds the flag to a program that needs it. After [`rt::libcalls`].
pub fn prepare(m: &mut Module, target: &Target) {
    if has_flag(&m.ctx) || Caps::new(target.feat).sse42 && target.feat.has(Feat::POPCNT) {
        return;
    }
    let need = m.funcs.iter().any(|f| {
        let c = Caps::new(target.feat | m.ctx.sym(f.sym).feat);
        f.layout.iter().any(|&b| f.block_insts(b).any(|v| wants(f, c, v)))
    });
    if !need {
        return;
    }
    let shared = |m: &mut Module, name: &[u8], kind: SymKind| {
        let name = m.ctx.str(name);
        let mut s = Symbol::new(name, kind);
        s.linkage = Linkage::LinkOnceOdr;
        s.visibility = Visibility::Hidden;
        s.dso_local = true;
        m.ctx.comdats.push((name, ComdatKind::Any));
        s.comdat = m.ctx.comdats.len() as u32;
        m.ctx.add_sym(s)
    };
    let flag = shared(m, FLAG, SymKind::Data { size: 1, init: Init::Zero, constant: false });
    // Not with the zeros of the program, which may be gigabytes: the code could not reach it.
    let data = m.ctx.str(b".data.__zeus_v2");
    m.ctx.syms[flag.0 as usize].section = data;
    let sig = m.ctx.sig(Sig { ret: Ty::VOID, ..Sig::default() });
    let attrs = FnAttr::NOUNWIND | FnAttr::NOINLINE | FnAttr::COLD | FnAttr::OPTSIZE;
    let body = m.funcs.len() as u32;
    let init = shared(m, INIT, SymKind::Func { sig, body: Some(body), attrs });
    m.ctx.ctors.push((0, init, None));
    let quad = m.ctx.types.strukt(&[Ty::I32; 4], false);
    let cpuid = InlineAsm {
        template: (*b"cpuid").into(),
        constraints: (*b"={ax},={bx},={cx},={dx},{ax},{cx},~{dirflag},~{fpsr},~{flags}").into(),
        side_effect: true,
        align_stack: false,
        intel: false,
        can_unwind: false,
        sig: m.ctx.sig(Sig { ret: quad, params: [Ty::I32; 2].into(), ..Sig::default() }),
        elem_types: [Ty::VOID; 2].into(),
    };
    let mut f = Func::new(&m.ctx, init, sig);
    f.attrs = attrs;
    f.asms = vec![cpuid];
    let b = f.add_block();
    let (one, zero) = (f.iconst(Ty::I32, 1), f.iconst(Ty::I32, 0));
    let a = f.add_extra_vals(&[one, zero]);
    let r = f.push(b, Inst { sub: FnAttr::NOUNWIND.0 as u16, ..Inst::new(Op::Asm, quad, a, 2, 0) });
    let c = f.push(b, Inst::new(Op::ExtractValue, Ty::I32, r.0, 2, 0));
    let bits = f.iconst(Ty::I32, 1 << 19 | 1 << 20 | 1 << 23);
    let x = f.push(b, Inst::bin(Op::And, Ty::I32, c, bits));
    let x = f.push(b, Inst::icmp(IPred::Eq, x, bits));
    let x = f.push(b, Inst::un(Op::ZExt, Ty::I8, x));
    let p = f.sym_addr(flag, 0);
    f.push(b, Inst::store(x, p, Mem::plain(0)));
    f.push(b, Inst::ret(Val::NONE));
    m.funcs.push(f);
    m.ctx.runtime.push((flag, sig));
}

impl Lg<'_> {
    /// `fast` where the flag is set, `slow` elsewhere, or `None` when this program has no flag. `fast` may use what x64 only does for an intrinsic
    /// marked `EXACT`: the processor is known to have it.
    pub fn either(&mut self, fast: impl FnOnce(&mut Self) -> Val, slow: impl FnOnce(&mut Self) -> Val) -> Val {
        let flag = self.ctx.runtime[rt::V2_FLAG].0;
        let at = self.at;
        let (before, after) = self.split(at);
        let quick = self.block_after(before);
        let old = self.f.new_block();
        self.f.layout.push(old);
        let p = self.f.sym_addr(flag, 0);
        let v = self.f.push(before, Inst::load(Ty::I8, p, Mem::plain(0)));
        let zero = self.f.iconst(Ty::I8, 0);
        let c = self.f.push(before, Inst::icmp(IPred::Ne, v, zero));
        self.f.push(before, Inst { sub: u16::MAX, ..Inst::cond_br(c, quick, old) });
        self.at = self.f.push(quick, Inst::br(after));
        let x = fast(self);
        self.at = self.f.push(old, Inst::br(after));
        let y = slow(self);
        if let Some(&n) = self.f.counts.get(before.ix()) {
            self.f.set_count(quick, n);
            self.f.set_count(old, 0);
        }
        self.at = at;
        let phi = self.f.phi(self.ty(x), &[(x, quick), (y, old)]);
        self.emit(phi)
    }
    pub fn can_choose(&self) -> bool {
        has_flag(self.ctx) && !self.f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE)
    }
    /// A count of bits, by the instruction if it is there. False if `v` is something else.
    pub fn count_bits(&mut self, v: Val) -> bool {
        if self.f.op(v) != Op::Intrin || !self.can_choose() || Intrinsic::from(self.f.inst(v).sub) != Intrinsic::Ctpop || !wants(self.f, self.c, v) {
            return false;
        }
        let ty = self.ty(v);
        let x = self.f.args(v)[0];
        let r = self.either(
            |l| {
                let r = l.intrin(Intrinsic::Ctpop, ty, &[x]);
                l.f.inst_mut(r).flags.set(Fl::EXACT);
                r
            },
            |l| l.intrin(Intrinsic::Ctpop, ty, &[x]),
        );
        self.replace(v, r);
        true
    }
}
