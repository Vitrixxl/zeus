//! Copies of a size that is only known when the program runs: most are of 2 to 32 bytes. A function of ours, next to the code that calls it, does them with two to
//! eight loads and stores that overlap and leaves every register alone but rax and the vector ones; the C library does the long ones. The same for `memcmp` and
//! `bcmp`, which mostly compare 8 bytes or less (keys, names).
use zeus_ir::*;

pub const COPY: &[u8] = b"__zeus_copy";
pub const COMPARE: &[u8] = b"__zeus_compare";

/// rdi: to, rsi: from, rdx: size. Everything is read before anything is written: the areas may overlap.
const BODY: &str = "
cmpq $$16, %rdx
ja 5f
cmpl $$8, %edx
jae 4f
cmpl $$4, %edx
jae 3f
cmpl $$1, %edx
jb 1f
movzbl (%rsi), %eax
je 2f
movzwl -2(%rsi,%rdx), %eax
movd %eax, %xmm0
movzbl (%rsi), %eax
movb %al, (%rdi)
movd %xmm0, %eax
movw %ax, -2(%rdi,%rdx)
1: retq
2: movb %al, (%rdi)
retq
3: movd (%rsi), %xmm0
movd -4(%rsi,%rdx), %xmm1
movd %xmm0, (%rdi)
movd %xmm1, -4(%rdi,%rdx)
retq
4: movq (%rsi), %xmm0
movq -8(%rsi,%rdx), %xmm1
movq %xmm0, (%rdi)
movq %xmm1, -8(%rdi,%rdx)
retq
5: movups (%rsi), %xmm0
movups -16(%rsi,%rdx), %xmm1
cmpq $$32, %rdx
ja 6f
movups %xmm0, (%rdi)
movups %xmm1, -16(%rdi,%rdx)
retq
6: cmpq $$128, %rdx
ja 8f
movups 16(%rsi), %xmm2
movups -32(%rsi,%rdx), %xmm3
cmpl $$64, %edx
ja 7f
movups %xmm0, (%rdi)
movups %xmm2, 16(%rdi)
movups %xmm3, -32(%rdi,%rdx)
movups %xmm1, -16(%rdi,%rdx)
retq
7: movups 32(%rsi), %xmm4
movups 48(%rsi), %xmm5
movups -64(%rsi,%rdx), %xmm6
movups -48(%rsi,%rdx), %xmm7
movups %xmm0, (%rdi)
movups %xmm2, 16(%rdi)
movups %xmm4, 32(%rdi)
movups %xmm5, 48(%rdi)
movups %xmm6, -64(%rdi,%rdx)
movups %xmm7, -48(%rdi,%rdx)
movups %xmm3, -32(%rdi,%rdx)
movups %xmm1, -16(%rdi,%rdx)
retq
8: pushq %rcx
pushq %rdx
pushq %rsi
pushq %rdi
pushq %r8
pushq %r9
pushq %r10
pushq %r11
subq $$8, %rsp
callq memmove@PLT
addq $$8, %rsp
popq %r11
popq %r10
popq %r9
popq %r8
popq %rdi
popq %rsi
popq %rdx
popq %rcx
retq
";

/// rdi, rsi: the areas, rdx: size. eax: negative, 0, or positive. Changes r11 too.
const COMPARE_BODY: &str = "
cmpq $$8, %rdx
jb 3f
movq (%rdi), %rax
movq (%rsi), %r11
cmpq %r11, %rax
jne 2f
cmpq $$16, %rdx
ja 6f
movq -8(%rdi,%rdx), %rax
movq -8(%rsi,%rdx), %r11
1: cmpq %r11, %rax
jne 2f
xorl %eax, %eax
retq
2: bswapq %rax
bswapq %r11
cmpq %r11, %rax
sbbl %eax, %eax
orl $$1, %eax
retq
3: cmpl $$4, %edx
jb 4f
movl (%rdi), %eax
movl (%rsi), %r11d
cmpl %r11d, %eax
jne 2b
movl -4(%rdi,%rdx), %eax
movl -4(%rsi,%rdx), %r11d
jmp 1b
4: xorl %eax, %eax
testl %edx, %edx
je 5f
movzbl (%rdi), %eax
movzbl (%rsi), %r11d
subl %r11d, %eax
jne 5f
cmpl $$1, %edx
je 5f
movzwl -2(%rdi,%rdx), %eax
movzwl -2(%rsi,%rdx), %r11d
jmp 1b
5: retq
6: cmpq $$64, %rdx
ja 9f
movdqu (%rdi), %xmm0
movdqu (%rsi), %xmm1
pcmpeqb %xmm1, %xmm0
pmovmskb %xmm0, %eax
subl $$65535, %eax
jne 7f
cmpl $$32, %edx
jbe 8f
movdqu 16(%rdi), %xmm0
movdqu 16(%rsi), %xmm1
pcmpeqb %xmm1, %xmm0
pmovmskb %xmm0, %eax
subl $$65535, %eax
jne 10f
cmpl $$48, %edx
jbe 8f
movdqu 32(%rdi), %xmm0
movdqu 32(%rsi), %xmm1
pcmpeqb %xmm1, %xmm0
pmovmskb %xmm0, %eax
subl $$65535, %eax
jne 11f
8: movdqu -16(%rdi,%rdx), %xmm0
movdqu -16(%rsi,%rdx), %xmm1
pcmpeqb %xmm1, %xmm0
pmovmskb %xmm0, %eax
subl $$65535, %eax
jne 12f
retq
7: bsfl %eax, %eax
movzbl (%rdi,%rax), %r11d
movzbl (%rsi,%rax), %eax
jmp 13f
10: bsfl %eax, %eax
movzbl 16(%rdi,%rax), %r11d
movzbl 16(%rsi,%rax), %eax
jmp 13f
11: bsfl %eax, %eax
movzbl 32(%rdi,%rax), %r11d
movzbl 32(%rsi,%rax), %eax
jmp 13f
12: bsfl %eax, %eax
addq %rdx, %rax
movzbl -16(%rdi,%rax), %r11d
movzbl -16(%rsi,%rax), %eax
13: subl %eax, %r11d
movl %r11d, %eax
retq
9: pushq %rcx
pushq %rdx
pushq %rsi
pushq %rdi
pushq %r8
pushq %r9
pushq %r10
callq memcmp@PLT
popq %r10
popq %r9
popq %r8
popq %rdi
popq %rsi
popq %rdx
popq %rcx
retq
";

/// Adds them to a program that copies or compares areas of variable size. The copy comes last in [`Ctx::runtime`]: x64 looks there. A comparison is a call to
/// another function, that keeps more registers.
pub fn prepare(m: &mut Module) {
    let small = |f: &Func| f.attrs.any(FnAttr::OPTSIZE | FnAttr::MINSIZE);
    // A program that brings its own (a C library, a kernel) knows what it wants.
    let own = (0..m.ctx.syms.len() as u32).map(Sym).any(|s| matches!(m.ctx.name(s), b"memcpy" | b"memmove" | b"memcmp" | b"bcmp") && !m.ctx.sym(s).is_decl());
    if own {
        return;
    }
    if m.ctx.runtime.last().is_some_and(|r| r.0.0 != u32::MAX && m.ctx.name(r.0) == COPY) {
        return;
    }
    // Comparisons: (function, call).
    let of_c: Vec<Sym> = (0..m.ctx.syms.len() as u32).map(Sym).filter(|&s| matches!(m.ctx.name(s), b"memcmp" | b"bcmp") && m.ctx.sym(s).is_decl()).collect();
    let mut calls: Vec<(usize, Val)> = Vec::new();
    if !of_c.is_empty() {
        for (n, f) in m.funcs.iter().enumerate().filter(|(_, f)| !small(f)) {
            for &b in &f.layout {
                calls.extend(f.block_insts(b).filter(|&v| compares(&m.ctx, f, v, &of_c)).map(|v| (n, v)));
            }
        }
    }
    if let Some(&(n, v)) = calls.first() {
        let old = m.ctx.get_sig(SigId(m.funcs[n].inst(v).c)).clone();
        let sig = m.ctx.sig(Sig { ret: old.ret, params: old.params.clone(), cc: CallConv::PreserveMost, ..Sig::default() });
        let sym = add(m, COMPARE, COMPARE_BODY, sig);
        for (n, v) in calls {
            let f = &mut m.funcs[n];
            let to = f.sym_addr(sym, 0);
            let args: Vec<Val> = std::iter::once(to).chain(f.args(v).iter().copied()).collect();
            let a = f.add_extra_vals(&args);
            let i = f.inst_mut(v);
            (i.a, i.c) = (a, sig.0);
            i.flags = i.flags.without(Fl::TAIL);
        }
    }
    let copies = m.funcs.iter().any(|f| {
        !small(f)
            && f.layout.iter().any(|&b| {
                f.block_insts(b).any(|v| {
                    let i = f.inst(v);
                    matches!(i.op, Op::MemCpy | Op::MemMove) && !i.flags.has(Fl::INLINE) && f.as_iconst(i.vc()).is_none()
                })
            })
    });
    if copies {
        let sig = m.ctx.sig(Sig { ret: Ty::VOID, ..Sig::default() });
        let sym = add(m, COPY, BODY, sig);
        m.ctx.runtime.push((sym, sig));
    }
}

/// `memcmp(p, q, n)` of the C library, n unknown.
fn compares(ctx: &Ctx, f: &Func, v: Val, of_c: &[Sym]) -> bool {
    let i = f.inst(v);
    if i.op != Op::Call || i.call_attrs().any(FnAttr::NOBUILTIN | FnAttr::RETURNS_TWICE) || i.flags.has(Fl::MUSTTAIL) || !f.callee_sym(v).is_some_and(|s| of_c.contains(&s)) {
        return false;
    }
    let s = ctx.get_sig(SigId(i.c));
    let a = f.args(v);
    s.ret == Ty::I32 && *s.params == [Ty::PTR, Ty::PTR, Ty::I64] && !s.vararg && s.cc == CallConv::C && f.as_iconst(a[2]).is_none()
}

/// A function that is its assembly, one for the whole program whatever the number of modules that have it.
fn add(m: &mut Module, name: &[u8], body: &str, sig: SigId) -> Sym {
    let name = m.ctx.str(name);
    let attrs = FnAttr::NOUNWIND | FnAttr::NOINLINE | FnAttr::NAKED;
    let mut s = Symbol::new(name, SymKind::Func { sig, body: Some(m.funcs.len() as u32), attrs });
    s.linkage = Linkage::LinkOnceOdr;
    s.visibility = Visibility::Hidden;
    s.dso_local = true;
    m.ctx.comdats.push((name, ComdatKind::Any));
    s.comdat = m.ctx.comdats.len() as u32;
    let sym = m.ctx.add_sym(s);
    // (Its assembly is what keeps the registers: to x64 it is a function as another.)
    let plain = Sig { cc: CallConv::C, ..m.ctx.get_sig(sig).clone() };
    let plain = m.ctx.sig(plain);
    let mut f = Func::new(&m.ctx, sym, plain);
    f.attrs = attrs;
    let nothing = m.ctx.sig(Sig { ret: Ty::VOID, ..Sig::default() });
    f.asms = vec![InlineAsm {
        template: body.as_bytes().into(),
        constraints: (*b"").into(),
        side_effect: true,
        align_stack: false,
        intel: false,
        can_unwind: false,
        sig: nothing,
        elem_types: [].into(),
    }];
    let b = f.add_block();
    f.push(b, Inst { sub: FnAttr::NOUNWIND.0 as u16, ..Inst::new(Op::Asm, Ty::VOID, 0, 0, 0) });
    f.push(b, Inst::new(Op::Unreachable, Ty::VOID, 0, 0, 0));
    m.funcs.push(f);
    sym
}
