//! Inline assembly: its operands go in registers fixed here, one each; the allocator works around them.
use super::*;

#[derive(Clone, Debug, Default)]
struct Con {
    out: bool,
    early: bool,
    indirect: bool,
    /// Indirect output that can be a register: stored after.
    deref: bool,
    /// Letters, or a register or flag name between braces.
    code: String,
    /// Same register as that operand.
    tied: Option<usize>,
}

/// A register named in a constraint: allocator's number, or 32 + n for st(n).
fn register(n: &str) -> Option<u8> {
    const G: [[&str; 5]; 8] = [
        ["rax", "eax", "ax", "al", "ah"],
        ["rcx", "ecx", "cx", "cl", "ch"],
        ["rdx", "edx", "dx", "dl", "dh"],
        ["rbx", "ebx", "bx", "bl", "bh"],
        ["rsp", "esp", "sp", "spl", ""],
        ["rbp", "ebp", "bp", "bpl", ""],
        ["rsi", "esi", "si", "sil", ""],
        ["rdi", "edi", "di", "dil", ""],
    ];
    if let Some(k) = G.iter().position(|r| r.contains(&n)) {
        return Some(k as u8);
    }
    if let Some(r) = n.strip_prefix('r') {
        let r = r.trim_end_matches(['d', 'w', 'b']);
        return r.parse().ok().filter(|k| (8..16).contains(k));
    }
    if let Some(r) = n.strip_prefix("xmm").or_else(|| n.strip_prefix("ymm")) {
        return r.parse::<u8>().ok().filter(|&k| k < 16).map(|k| 16 + k);
    }
    match n {
        "st" => Some(32),
        _ => n.strip_prefix("st(")?.strip_suffix(')')?.parse::<u8>().ok().map(|k| 32 + k),
    }
}

fn flag(c: &str) -> Option<Cc> {
    Some(match c {
        "o" => Cc::O,
        "no" => Cc::No,
        "b" | "c" | "nae" => Cc::B,
        "ae" | "nb" | "nc" => Cc::Ae,
        "e" | "z" => Cc::E,
        "ne" | "nz" => Cc::Ne,
        "be" | "na" => Cc::Be,
        "a" | "nbe" => Cc::A,
        "s" => Cc::S,
        "ns" => Cc::Ns,
        "p" => Cc::P,
        "np" => Cc::Np,
        "l" | "nge" => Cc::L,
        "ge" | "nl" => Cc::Ge,
        "le" | "ng" => Cc::Le,
        "g" | "nle" => Cc::G,
        _ => return None,
    })
}

/// Splits a constraint string: operands, and names of what is destroyed.
fn parse(s: &str) -> Res<(Vec<Con>, Vec<String>)> {
    let (mut cons, mut lost) = (Vec::new(), Vec::new());
    for item in s.split(',').filter(|i| !i.is_empty()) {
        if let Some(c) = item.strip_prefix('~') {
            lost.push(c.trim_matches(['{', '}']).to_string());
            continue;
        }
        let mut c = Con::default();
        let mut t = item;
        loop {
            let Some(first) = t.chars().next() else { break };
            match first {
                '=' => c.out = true,
                '&' => c.early = true,
                '*' => c.indirect = true,
                '%' => {}
                '!' => return Err(format!("x64: inline assembly constraint {item}")),
                _ => break,
            }
            t = &t[1..];
        }
        // Alternatives: the first one is as good as another.
        let t = t.split('|').next().unwrap_or("");
        if !c.out && t.starts_with(|c: char| c.is_ascii_digit()) {
            c.tied = t.trim_end_matches(|c: char| !c.is_ascii_digit()).parse().ok();
        }
        c.code = t.to_string();
        cons.push(c);
    }
    Ok((cons, lost))
}

impl Isel<'_> {
    pub(super) fn inline_asm(&mut self, v: Val) -> Res {
        let i = *self.f.inst(v);
        let id = i.c;
        let x = &self.f.asms[id as usize];
        let text = std::str::from_utf8(&x.constraints).map_err(|_| "x64: inline assembly constraints")?;
        let err = |c: &Con| Err(format!("x64: inline assembly constraint {:?}", c.code));
        let (mut cons, lost) = parse(text)?;
        let args = self.f.args(v);
        let mut clobbers: Mask = 0;
        let mut st_lost = 0u32;
        for c in &lost {
            match register(c) {
                Some(r) if r < 32 => clobbers |= 1 << r,
                Some(r) => st_lost |= 1 << (r - 32),
                None => {}
            }
        }
        // The type of each operand, and the argument it reads.
        let mut leaves = Vec::new();
        if !i.ty.is_void() {
            if i.ty.is_agg() {
                for k in 0..self.ctx.types.fields(i.ty) {
                    leaves.push(self.ctx.types.field(i.ty, k).0);
                }
            } else {
                leaves.push(i.ty);
            }
        }
        let (mut next_arg, mut next_out) = (0, 0);
        let mut arg = vec![Val::NONE; cons.len()];
        let mut field = vec![NONE; cons.len()];
        let mut tys = vec![Ty::VOID; cons.len()];
        for (k, c) in cons.iter_mut().enumerate() {
            if c.out && !c.indirect {
                field[k] = next_out as u32;
                tys[k] = *leaves.get(next_out).ok_or("x64: inline assembly with fewer results than outputs")?;
                next_out += 1;
            } else {
                arg[k] = *args.get(next_arg).ok_or("x64: inline assembly with too few arguments")?;
                tys[k] = self.f.ty(arg[k]);
                if c.indirect && c.out && (c.code.contains(['r', 'q', 'g', 'x', 'X']) || c.code.starts_with('{')) {
                    (c.indirect, c.deref) = (false, true);
                    tys[k] = *x.elem_types.get(next_arg).ok_or("x64: inline assembly without the type of an operand")?;
                }
                next_arg += 1;
            }
        }
        // Registers: named ones, then any.
        let mut reg = vec![255u8; cons.len()];
        let mut flags_out = Vec::new();
        for (k, c) in cons.iter().enumerate() {
            if let Some(n) = c.code.strip_prefix('{').and_then(|n| n.strip_suffix('}')) {
                if let Some(cc) = n.strip_prefix("@cc") {
                    flags_out.push((k, flag(cc).ok_or_else(|| format!("x64: inline assembly flag {n}"))?));
                } else {
                    reg[k] = register(n).ok_or_else(|| format!("x64: inline assembly register {n}"))?;
                }
                continue;
            }
            if c.indirect || c.tied.is_some() {
                continue;
            }
            for l in c.code.chars() {
                reg[k] = match l {
                    'a' | 'A' => 0,
                    'b' => 3,
                    'c' => 1,
                    'd' => 2,
                    'S' => 6,
                    'D' => 7,
                    't' => 32,
                    'u' => 33,
                    _ => continue,
                };
                break;
            }
        }
        let mut ins: Mask = 0;
        let mut outs: Mask = 0;
        for (k, c) in cons.iter().enumerate() {
            if reg[k] < 32 {
                if c.out { outs |= 1 << reg[k] } else { ins |= 1 << reg[k] }
            }
        }
        // Without AVX2, `legal` holds 32 bytes of integers as two halves, and an operand is one register.
        if !self.feat.has(Feat::AVX2) && tys.iter().zip(cons.iter()).any(|(t, c)| !c.indirect && t.is_vec() && t.scalar().is_int() && t.bits() == 256) {
            return Err("x64: 256 bits of integers as an operand of inline assembly need AVX2".into());
        }
        let mut ops = vec![AsmOp::Imm(0); cons.len()];
        // Outputs, inputs, then the addresses of memory operands.
        let sp = 1u32 << 4 | if self.m.frame_pointer || self.m.dynamic { 1 << 5 } else { 0 } | (self.m.realign as u32) << 3;
        let kept = self.m.kept;
        let pick = |class: Mask, avoid: Mask, soft: Mask| -> Res<u8> {
            let all = class & !avoid & !sp;
            let free = if all & !soft != 0 { all & !soft } else { all };
            // Those that need no saving first.
            let best = if free & !kept != 0 { free & !kept } else { free };
            if best == 0 { Err("x64: inline assembly needs too many registers".into()) } else { Ok(best.trailing_zeros() as u8) }
        };
        let immediate = |this: &Self, v: Val| -> Option<AsmOp> {
            let i = this.f.inst(this.origin(v));
            match i.op {
                Op::IConst => Some(AsmOp::Imm(sext(i.imm(), i.ty.bits()))),
                Op::SymAddr => Some(AsmOp::Sym(i.a, i.sym_off())),
                Op::BlockAddr if Sym(i.a) == this.f.sym => Some(AsmOp::Label(Block(i.b))),
                _ => None,
            }
        };
        let mut wants_mem = Vec::new();
        for (k, c) in cons.iter().enumerate() {
            if c.indirect {
                wants_mem.push(k);
                continue;
            }
            if c.tied.is_some() || reg[k] != 255 || flags_out.iter().any(|f| f.0 == k) {
                continue;
            }
            let has = |l: &[char]| c.code.contains(l);
            let xmm = has(&['x', 'v', 'Y']) || !has(&['r', 'q', 'Q', 'R', 'l', 'g', 'X', 'i', 'n']) && class_of(tys[k]).0;
            if !c.out && has(&['i', 'n', 's', 'e', 'Z', 'I', 'J', 'K', 'L', 'M', 'N', 'G', 'O', 'g', 'X', 'p']) {
                if let Some(m) = immediate(self, arg[k]) {
                    ops[k] = m;
                    continue;
                }
                if !has(&['r', 'q', 'g', 'X', 'x', 'm', 'p', 'R', 'l', 'Q']) {
                    return err(c);
                }
            }
            if xmm || has(&['r', 'q', 'Q', 'R', 'l', 'g', 'X', 'p', 'm', 'o', 'V']) {
                if has(&['m', 'o', 'V']) && !has(&['r', 'q', 'Q', 'R', 'l', 'g', 'X', 'x', 'v']) {
                    // A value that must be in memory.
                    return err(c);
                }
                let class = if xmm { XMMS } else if has(&['Q']) && !has(&['r', 'g']) { 0xf } else { GPRS };
                let r = if c.out {
                    pick(class, clobbers | outs | if c.early { ins } else { 0 }, ins)?
                } else {
                    let early = cons.iter().enumerate().filter(|o| o.1.early && reg[o.0] < 32).fold(0, |a, o| a | 1 << reg[o.0]);
                    pick(class, clobbers | ins | early, outs)?
                };
                reg[k] = r;
                if c.out { outs |= 1 << r } else { ins |= 1 << r }
                continue;
            }
            return err(c);
        }
        for (k, c) in cons.iter().enumerate() {
            if let Some(o) = c.tied {
                reg[k] = *reg.get(o).ok_or("x64: inline assembly operand tied to nothing")?;
                if cons[o].indirect {
                    return err(c);
                }
                if reg[k] < 32 {
                    ins |= 1 << reg[k];
                }
            }
        }
        // Memory: straight from its symbol or frame, or through a register that nothing overwrites.
        let mut pairs = Vec::new();
        for k in wants_mem {
            let a = self.addr(arg[k])?;
            let fixed = !a.base.is_v() && (a.idx.is_none() || a.idx.as_sym().is_some());
            if fixed {
                ops[k] = AsmOp::Mem(a);
                continue;
            }
            let r = pick(GPRS, clobbers | ins | outs, 0)?;
            ins |= 1 << r;
            let p = if a.idx.is_none() && a.scale == 0 && a.base.is_v() {
                a.base
            } else {
                let t = self.gpr(Size::Q);
                self.emit(MInst::new(O::LEA, Size::Q).d(t).mem(a));
                t
            };
            pairs.push((R::phys(r), p));
            ops[k] = AsmOp::Mem(Addr::base(R::phys(r), if p == a.base { a.disp } else { 0 }));
        }
        // Inputs.
        let mut st_in: Vec<(u8, usize)> = Vec::new();
        for (k, c) in cons.iter().enumerate() {
            if c.out || c.indirect || reg[k] == 255 {
                continue;
            }
            if reg[k] >= 32 {
                st_in.push((reg[k] - 32, k));
                continue;
            }
            let (xmm, float) = (reg[k] >= 16, class_of(tys[k]).0);
            let r = match (xmm, float) {
                (true, true) | (false, false) => self.reg(arg[k])?,
                (false, true) => self.to_gpr(arg[k])?,
                (true, false) => {
                    let (a, d) = (self.reg(arg[k])?, self.xmm());
                    self.v2(if tys[k].bits() > 32 { V::MovqG } else { V::Movd }, d, a);
                    d
                }
            };
            pairs.push((R::phys(reg[k]), r));
        }
        for k in 0..cons.len() {
            if reg[k] == 255 {
                continue;
            }
            let ty = tys[k];
            ops[k] = match reg[k] {
                r if r >= 32 => AsmOp::St(r - 32),
                r if r >= 16 => AsmOp::Vec(r, ty.bits() > 128),
                r => AsmOp::Reg(r, exact(ty)),
            };
        }
        // x87 operands, deepest first.
        st_in.sort_unstable();
        for &(_, k) in st_in.iter().rev() {
            self.x87_push_any(arg[k])?;
        }
        let zeros: Vec<R> = flags_out.iter().map(|_| self.gpr(Size::D)).collect();
        for &z in &zeros {
            self.emit(MInst::movi(z, 0));
        }
        self.pcopy(&pairs);
        self.m.asms.push(MAsm { id, ops, uses: ins, defs: outs, clobbers: clobbers & !(1 << 4) });
        let mut a = MInst::new(O::ASM, Size::Q);
        a.imm = self.m.asms.len() as i32 - 1;
        self.emit(a);
        // Results.
        let agg = i.ty.is_agg();
        let want = |this: &mut Self, k: usize| -> Option<R> {
            if field[k] == NONE {
                return Some(this.new_reg(tys[k]));
            }
            if agg { this.field(v, field[k]) } else { Some(this.s.vmap[v.ix()]).filter(|r| r.is_some()) }
        };
        for (&(k, cc), &z) in flags_out.iter().zip(&zeros) {
            if let Some(d) = want(self, k) {
                self.emit(MInst::new(O::SETCC, Size::B).d(d).a(z).cc(cc));
            }
        }
        let (mut after, mut fix) = (Vec::new(), Vec::new());
        let mut stores = Vec::new();
        let mut st_out = Vec::new();
        for (k, c) in cons.iter().enumerate() {
            if !c.out || c.indirect || reg[k] == 255 {
                continue;
            }
            if reg[k] >= 32 {
                st_out.push((reg[k], k));
                continue;
            }
            let Some(d) = want(self, k) else { continue };
            if c.deref {
                stores.push((d, k));
            }
            let (xmm, float) = (reg[k] >= 16, class_of(tys[k]).0);
            let p = R::phys(reg[k]);
            if xmm == float && tys[k] != Ty::I1 {
                after.push((d, p));
            } else if tys[k] == Ty::I1 {
                let t = self.gpr(Size::D);
                after.push((t, p));
                fix.push(MInst::new(O::AND, Size::D).d(d).a(t).i(1));
            } else if float {
                let t = self.gpr(Size::Q);
                after.push((t, p));
                fix.push(MInst::new(O::v(Shape::V2, if tys[k].bits() > 32 { V::MovqG } else { V::Movd }), Size::Q).d(d).b(t));
            } else {
                let t = self.xmm();
                after.push((t, p));
                fix.push(MInst::new(O::v(Shape::Store, if tys[k].bits() > 32 { V::MovqG } else { V::Movd }), Size::Q).d(d).a(t));
            }
        }
        self.pcopy(&after);
        for x in fix {
            self.emit(x);
        }
        for (r, k) in stores {
            let a = self.addr(arg[k])?;
            if class_of(tys[k]).0 {
                let l = self.load_op(tys[k], false);
                self.emit(MInst { op: O::v(Shape::Store, l.op.vop()), ..l }.a(r).mem(a));
            } else {
                self.emit(MInst::new(O::ST, exact(tys[k])).a(r).mem(a));
            }
        }
        // What is left on the x87 stack: results, then the inputs that were neither consumed nor overwritten.
        st_out.sort_unstable();
        for &(_, k) in &st_out {
            self.x87_asm_result(v, if agg { field[k] } else { NONE }, tys[k])?;
        }
        for &(n, k) in &st_in {
            let consumed = cons[k].tied.is_some() || st_lost >> n & 1 != 0 || st_out.iter().any(|o| o.0 == 32 + n);
            if !consumed {
                self.x87_drop();
            }
        }
        Ok(())
    }
}
