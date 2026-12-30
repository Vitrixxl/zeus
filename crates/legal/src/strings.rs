//! Instructions that read and write registers of their own: the string comparisons of SSE 4.2 and two rounds of SHA-256. They become inline assembly, which
//! knows how to say it.
use crate::{Lg, Res, rt};
use zeus_ir::*;

pub const SIGS: usize = 7;

/// By signature: strings that end by themselves (index, mask, one flag), of a given length (the same), the rounds.
pub fn sigs() -> [(Ty, Vec<Ty>); SIGS] {
    let v = Ty::vec(16, Ty::I8).unwrap();
    let w = Ty::vec(4, Ty::I32).unwrap();
    let (two, four) = (vec![v, v], vec![v, Ty::I32, v, Ty::I32]);
    [(Ty::I32, two.clone()), (v, two.clone()), (Ty::I8, two), (Ty::I32, four.clone()), (v, four.clone()), (Ty::I8, four), (w, vec![w, w, w])]
}

/// Which of these, if it is one: length given, mask wanted, flag wanted.
pub fn kind(i: Intrinsic) -> Option<(bool, bool, &'static str)> {
    use Intrinsic::*;
    Some(match i {
        X86Pcmpistri => (false, false, ""),
        X86Pcmpistrm => (false, true, ""),
        X86Pcmpistria => (false, false, "a"),
        X86Pcmpistric => (false, false, "c"),
        X86Pcmpistrio => (false, false, "o"),
        X86Pcmpistris => (false, false, "s"),
        X86Pcmpistriz => (false, false, "z"),
        X86Pcmpestri => (true, false, ""),
        X86Pcmpestrm => (true, true, ""),
        X86Pcmpestria => (true, false, "a"),
        X86Pcmpestric => (true, false, "c"),
        X86Pcmpestrio => (true, false, "o"),
        X86Pcmpestris => (true, false, "s"),
        X86Pcmpestriz => (true, false, "z"),
        _ => return None,
    })
}

impl Lg<'_> {
    pub fn strings(&mut self, v: Val, which: Intrinsic, args: &[Val]) -> Res {
        let ret = self.f.inst(v).ty;
        let (template, constraints, sig, given, ty) = if which == Intrinsic::X86Sha256rnds2 {
            // (state, state, message and constants): the last one is xmm0.
            ("sha256rnds2 $2, $0".to_string(), "=x,0,x,{xmm0},~{dirflag},~{fpsr},~{flags}".to_string(), 6, args.to_vec(), ret)
        } else {
            let (long, mask, flag) = kind(which).unwrap();
            let how = self.f.as_iconst(*args.last().unwrap()).ok_or("the kind of a string comparison must be a constant")?;
            let vex = if self.c.feat.has(Feat::AVX) { "v" } else { "" };
            let name = format!("{vex}pcmp{}str{}", if long { "e" } else { "i" }, if mask { "m" } else { "i" });
            let (out, lost) = match (flag, mask) {
                ("", false) => ("={cx}", ""),
                ("", true) => ("={xmm0}", ""),
                (f, _) => (["={@cca}", "={@ccc}", "={@cco}", "={@ccs}", "={@ccz}"]["acosz".find(f).unwrap()], ",~{cx}"),
            };
            let (a, b, more) = if long { (1, 3, "x,{ax},x,{dx}") } else { (1, 2, "x,x") };
            let c = format!("{out},{more}{lost},~{{dirflag}},~{{fpsr}},~{{flags}}");
            let sig = if long { 3 } else { 0 } + if !flag.is_empty() { 2 } else { mask as usize };
            let ty = if flag.is_empty() { ret } else { Ty::I8 };
            (format!("{name} $${how}, ${b}, ${a}"), c, sig, args[..args.len() - 1].to_vec(), ty)
        };
        let (_, sig) = *self.ctx.runtime.get(rt::ASM_STRINGS + sig).ok_or("zeus_legal::libcalls was not called")?;
        let asm = InlineAsm {
            template: template.into_bytes().into(),
            constraints: constraints.into_bytes().into(),
            side_effect: false,
            align_stack: false,
            intel: false,
            can_unwind: false,
            sig,
            elem_types: vec![Ty::VOID; given.len()].into(),
        };
        let n = self.f.asms.iter().position(|a| *a == asm).unwrap_or_else(|| {
            self.f.asms.push(asm);
            self.f.asms.len() - 1
        });
        let given: Vec<Val> = given.iter().map(|&a| self.res(a)).collect();
        let a = self.f.add_extra_vals(&given);
        let sub = (FnAttr::NOUNWIND | FnAttr::READNONE).0 as u16;
        let mut r = self.emit(Inst { sub, ..Inst::new(Op::Asm, ty, a, given.len() as u32, n as u32) });
        if ty != ret {
            r = self.emit(Inst::un(Op::ZExt, ret, r));
        }
        self.replace(v, r);
        Ok(())
    }
}
