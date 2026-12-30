//! Intrinsics of x86 that are one rare instruction, or a few, with nothing for the optimizer to know: read as the inline assembly somebody would
//! have written. The text is AT&T's, the operands LLVM's.
use crate::InlineAsm;

const MEM: &str = "~{memory}";
const FLAGS: &str = "~{flags}";

/// (name after `llvm.x86.`, text, operands, what else it changes)
#[rustfmt::skip]
const TABLE: &[(&str, &str, &str, &[&str])] = &[
    // SHA.
    ("sha1msg1", "sha1msg1 $2, $0", "=x,0,x", &[]),
    ("sha1msg2", "sha1msg2 $2, $0", "=x,0,x", &[]),
    ("sha1nexte", "sha1nexte $2, $0", "=x,0,x", &[]),
    ("sha1rnds4", "sha1rnds4 $3, $2, $0", "=x,0,x,i", &[]),
    ("sha256msg1", "sha256msg1 $2, $0", "=x,0,x", &[]),
    ("sha256msg2", "sha256msg2 $2, $0", "=x,0,x", &[]),
    ("sha256rnds2", "sha256rnds2 %xmm0, $2, $0", "=x,0,x,{xmm0}", &[]),
    // Galois fields.
    ("vgf2p8mulb.128", "gf2p8mulb $2, $0", "=x,0,x", &[]),
    ("vgf2p8mulb.256", "vgf2p8mulb $2, $1, $0", "=x,x,x", &[]),
    ("vgf2p8affineqb.128", "gf2p8affineqb $3, $2, $0", "=x,0,x,i", &[]),
    ("vgf2p8affineqb.256", "vgf2p8affineqb $3, $2, $1, $0", "=x,x,x,i", &[]),
    ("vgf2p8affineinvqb.128", "gf2p8affineinvqb $3, $2, $0", "=x,0,x,i", &[]),
    ("vgf2p8affineinvqb.256", "vgf2p8affineinvqb $3, $2, $1, $0", "=x,x,x,i", &[]),
    // Vectors.
    ("sse41.phminposuw", "phminposuw $1, $0", "=x,x", &[]),
    ("sse2.maskmov.dqu", "maskmovdqu $1, $0", "x,x,{rdi}", &[MEM]),
    ("avx.vzeroall", "vzeroall", "", &["~{xmm0}", "~{xmm1}", "~{xmm2}", "~{xmm3}", "~{xmm4}", "~{xmm5}", "~{xmm6}", "~{xmm7}",
        "~{xmm8}", "~{xmm9}", "~{xmm10}", "~{xmm11}", "~{xmm12}", "~{xmm13}", "~{xmm14}", "~{xmm15}"]),
    // Only for their exceptions: clang names them where those are looked at, for the predicates always true or always false.
    ("avx.cmp.ps.256", "vcmpps $3, $2, $1, $0", "=x,x,x,i", &[MEM]),
    ("avx.cmp.pd.256", "vcmppd $3, $2, $1, $0", "=x,x,x,i", &[MEM]),
    // Reads with a register of indexes. The instruction clears its mask: it gets a copy.
    ("avx2.gather.d.d", "vmovaps $4, %xmm15\n\tvpgatherdd %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.d.d.256", "vmovaps $4, %ymm15\n\tvpgatherdd %ymm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.d", "vmovaps $4, %xmm15\n\tvpgatherqd %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.d.256", "vmovaps $4, %xmm15\n\tvpgatherqd %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.d.q", "vmovaps $4, %xmm15\n\tvpgatherdq %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.d.q.256", "vmovaps $4, %ymm15\n\tvpgatherdq %ymm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.q", "vmovaps $4, %xmm15\n\tvpgatherqq %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.q.256", "vmovaps $4, %ymm15\n\tvpgatherqq %ymm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.d.ps", "vmovaps $4, %xmm15\n\tvgatherdps %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.d.ps.256", "vmovaps $4, %ymm15\n\tvgatherdps %ymm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.ps", "vmovaps $4, %xmm15\n\tvgatherqps %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.ps.256", "vmovaps $4, %xmm15\n\tvgatherqps %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.d.pd", "vmovaps $4, %xmm15\n\tvgatherdpd %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.d.pd.256", "vmovaps $4, %ymm15\n\tvgatherdpd %ymm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.pd", "vmovaps $4, %xmm15\n\tvgatherqpd %xmm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("avx2.gather.q.pd.256", "vmovaps $4, %ymm15\n\tvgatherqpd %ymm15, ($2,$3,${5:c}), $0", "=&x,0,r,x,x,i", &["~{xmm15}", MEM]),
    ("mmx.emms", "emms", "", &[MEM]),
    // Random numbers: (number, whether there was one), from the carry.
    ("rdrand.16", "rdrand $0\n\tmovl $$0, $1\n\tadcl $$0, $1", "=&r,=&r", &[FLAGS]),
    ("rdrand.32", "rdrand $0\n\tmovl $$0, $1\n\tadcl $$0, $1", "=&r,=&r", &[FLAGS]),
    ("rdrand.64", "rdrand $0\n\tmovl $$0, $1\n\tadcl $$0, $1", "=&r,=&r", &[FLAGS]),
    ("rdseed.16", "rdseed $0\n\tmovl $$0, $1\n\tadcl $$0, $1", "=&r,=&r", &[FLAGS]),
    ("rdseed.32", "rdseed $0\n\tmovl $$0, $1\n\tadcl $$0, $1", "=&r,=&r", &[FLAGS]),
    ("rdseed.64", "rdseed $0\n\tmovl $$0, $1\n\tadcl $$0, $1", "=&r,=&r", &[FLAGS]),
    // Caches and memory.
    ("clflushopt", "clflushopt ($0)", "r", &[MEM]),
    ("clwb", "clwb ($0)", "r", &[MEM]),
    ("cldemote", "cldemote ($0)", "r", &[MEM]),
    ("clzero", "clzero", "{rax}", &[MEM]),
    ("directstore32", "movdiri $1, ($0)", "r,r", &[MEM]),
    ("directstore64", "movdiri $1, ($0)", "r,r", &[MEM]),
    ("movdir64b", "movdir64b ($1), $0", "r,r", &[MEM]),
    ("serialize", "serialize", "", &[MEM]),
    ("wbinvd", "wbinvd", "", &[MEM]),
    ("wbnoinvd", "wbnoinvd", "", &[MEM]),
    // Transactions. (`xbegin` to what follows it: there with -1, or after a failure with what it was.)
    ("xbegin", "movl $$-1, %eax\n\t.byte 0xc7, 0xf8, 0, 0, 0, 0", "={eax}", &[MEM]),
    ("xend", "xend", "", &[MEM]),
    ("xabort", "xabort $0", "i", &[MEM]),
    ("xtest", "xorl $0, $0\n\txtest\n\tsetne ${0:b}", "=&q", &[FLAGS, MEM]),
    ("xsusldtrk", "xsusldtrk", "", &[MEM]),
    ("xresldtrk", "xresldtrk", "", &[MEM]),
    // The state of the processor.
    ("fxsave", "fxsave ($0)", "r", &[MEM]),
    ("fxsave64", "fxsave64 ($0)", "r", &[MEM]),
    ("fxrstor", "fxrstor ($0)", "r", &[MEM]),
    ("fxrstor64", "fxrstor64 ($0)", "r", &[MEM]),
    ("xsave", "xsave ($0)", "r,{edx},{eax}", &[MEM]),
    ("xsave64", "xsave64 ($0)", "r,{edx},{eax}", &[MEM]),
    ("xsavec", "xsavec ($0)", "r,{edx},{eax}", &[MEM]),
    ("xsavec64", "xsavec64 ($0)", "r,{edx},{eax}", &[MEM]),
    ("xsaveopt", "xsaveopt ($0)", "r,{edx},{eax}", &[MEM]),
    ("xsaveopt64", "xsaveopt64 ($0)", "r,{edx},{eax}", &[MEM]),
    ("xrstor", "xrstor ($0)", "r,{edx},{eax}", &[MEM]),
    ("xrstor64", "xrstor64 ($0)", "r,{edx},{eax}", &[MEM]),
    // (Below the 128 bytes a function may use without saying so.)
    ("flags.read.u64", "leaq -128(%rsp), %rsp\n\tpushfq\n\tpopq $0\n\tleaq 128(%rsp), %rsp", "=r", &[MEM]),
    ("flags.write.u64", "leaq -128(%rsp), %rsp\n\tpushq $0\n\tpopfq\n\tleaq 128(%rsp), %rsp", "r", &[MEM, FLAGS, "~{dirflag}"]),
    ("rdfsbase.32", "rdfsbase $0", "=r", &[MEM]),
    ("rdfsbase.64", "rdfsbase $0", "=r", &[MEM]),
    ("rdgsbase.32", "rdgsbase $0", "=r", &[MEM]),
    ("rdgsbase.64", "rdgsbase $0", "=r", &[MEM]),
    ("wrfsbase.32", "wrfsbase $0", "r", &[MEM]),
    ("wrfsbase.64", "wrfsbase $0", "r", &[MEM]),
    ("wrgsbase.32", "wrgsbase $0", "r", &[MEM]),
    ("wrgsbase.64", "wrgsbase $0", "r", &[MEM]),
    ("rdpid", "rdpid ${0:q}", "=r", &[]),
    ("rdpmc", "rdpmc\n\tshlq $$32, %rdx\n\torq %rdx, %rax", "={rax},{ecx}", &["~{rdx}", FLAGS, MEM]),
    ("rdpru", "rdpru\n\tshlq $$32, %rdx\n\torq %rdx, %rax", "={rax},{ecx}", &["~{rdx}", FLAGS, MEM]),
    ("rdpkru", "xorl %ecx, %ecx\n\trdpkru", "={eax}", &["~{ecx}", "~{edx}", FLAGS, MEM]),
    ("wrpkru", "xorl %ecx, %ecx\n\txorl %edx, %edx\n\twrpkru", "{eax}", &["~{ecx}", "~{edx}", FLAGS, MEM]),
    ("ptwrite32", "ptwrite $0", "r", &[MEM]),
    ("ptwrite64", "ptwrite $0", "r", &[MEM]),
    // Waiting.
    ("sse3.monitor", "monitor", "{rax},{ecx},{edx}", &[MEM]),
    ("sse3.mwait", "mwait", "{ecx},{eax}", &[MEM]),
    ("monitorx", "monitorx", "{rax},{ecx},{edx}", &[MEM]),
    ("mwaitx", "mwaitx", "{ecx},{eax},{ebx}", &[MEM]),
    ("umonitor", "umonitor $0", "r", &[MEM]),
    ("umwait", "umwait $1\n\tsetb $0", "=q,r,{edx},{eax}", &[FLAGS, MEM]),
    ("tpause", "tpause $1\n\tsetb $0", "=q,r,{edx},{eax}", &[FLAGS, MEM]),
];

/// The place of an intrinsic in the table, by its whole name.
pub fn find(name: &[u8]) -> Option<u16> {
    let name = name.strip_prefix(b"llvm.x86.")?;
    TABLE.iter().position(|t| t.0.as_bytes() == name).map(|i| i as u16)
}

/// Its assembly. The signature is still to be given.
pub fn asm(at: u16) -> InlineAsm {
    let (_, text, operands, changes) = TABLE[at as usize];
    let mut constraints = operands.to_string();
    for c in changes {
        if !constraints.is_empty() {
            constraints.push(',');
        }
        constraints += c;
    }
    InlineAsm {
        template: text.as_bytes().into(),
        constraints: constraints.into_bytes().into(),
        // Those that only compute.
        side_effect: !changes.is_empty(),
        align_stack: false,
        intel: false,
        can_unwind: false,
        sig: crate::SigId(0),
        elem_types: Box::default(),
    }
}
