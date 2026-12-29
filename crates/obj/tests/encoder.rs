//! Every form of every instruction against llvm-mc (skipped when it is not there: `. outils/env.sh`).
use zeus_obj::*;
use std::process::Command;

struct T {
    a: Asm,
    text: Vec<String>,
    ends: Vec<usize>,
}

const SIZES: [Size; 4] = [Size::B, Size::W, Size::D, Size::Q];
const WIDE: [Size; 3] = [Size::W, Size::D, Size::Q];
const DQ: [Size; 2] = [Size::D, Size::Q];
const REGS: [Reg; 8] = [RAX, RCX, RBX, RSP, RSI, R8, R13, R15];
const FEW: [Reg; 3] = [RAX, RDI, R12];

fn mems() -> Vec<Mem> {
    vec![
        Mem::base(RAX, 0),
        Mem::base(RSP, 8),
        Mem::base(RBP, 0),
        Mem::base(R12, 0),
        Mem::base(R13, 128),
        Mem::base(RDI, -128),
        Mem::new(RDI, RSI, 4, 0x12345678),
        Mem::new(R8, R9, 8, -1),
        Mem::new(R13, RAX, 1, 0),
        Mem::new(Reg::NONE, RBX, 8, 256),
        Mem::new(Reg::NONE, R14, 2, 0),
        Mem::abs(0x1000),
        Mem::base(RCX, 16).seg(Seg::Fs),
    ]
}

fn suffix(sz: Size) -> &'static str {
    ["b", "w", "l", "q"][sz as usize]
}
fn r(sz: Size, r: Reg) -> String {
    if r.is_xmm() { format!("%xmm{}", r.hw()) } else { format!("%{}", names::GPR[sz as usize][r.0 as usize]) }
}
fn vr(y: bool, r: Reg) -> String {
    format!("%{}mm{}", if y { "y" } else { "x" }, r.hw())
}
fn m(m: Mem) -> String {
    let mut s = String::new();
    match m.seg {
        Seg::Fs => s += "%fs:",
        Seg::Gs => s += "%gs:",
        _ => {}
    }
    if m.disp != 0 || m.base.is_none() && m.index.is_none() {
        s += &m.disp.to_string();
    }
    if m.base.is_none() && m.index.is_none() {
        return s;
    }
    s += "(";
    if m.base.is_some() {
        s += &r(Size::Q, m.base);
    }
    if m.index.is_some() {
        s += &format!(",{},{}", r(Size::Q, m.index), m.scale);
    }
    s + ")"
}

impl T {
    fn new(vex: bool) -> T {
        T { a: Asm::new(vex), text: vec![], ends: vec![] }
    }
    fn t(&mut self, text: String, f: impl FnOnce(&mut Asm)) {
        f(&mut self.a);
        self.text.push(text);
        self.ends.push(self.a.len());
    }
    fn check(mut self) {
        let dir = std::env::temp_dir().join(format!("zeus-enc-{}-{}", std::process::id(), self.text.len()));
        std::fs::write(&dir, self.text.join("\n") + "\n").unwrap();
        let mc = Command::new("llvm-mc").args(["-triple=x86_64-linux-gnu", "-show-encoding"]).arg(&dir).output();
        std::fs::remove_file(&dir).unwrap();
        let Ok(out) = mc else { return eprintln!("llvm-mc not found: skipped") };
        let err = String::from_utf8_lossy(&out.stderr);
        assert!(out.status.success(), "{}", &err[..err.len().min(3000)]);
        let out = String::from_utf8(out.stdout).unwrap();
        let want: Vec<Vec<Option<u8>>> = out
            .lines()
            .filter_map(|l| l.split_once("encoding: [")?.1.split_once(']'))
            .map(|(e, _)| e.split(',').map(|b| u8::from_str_radix(b.strip_prefix("0x")?, 16).ok()).collect())
            .collect();
        assert_eq!(want.len(), self.text.len());
        let code = self.a.finish(zeus_ir::Sym(0)).unwrap().bytes;
        let (mut from, mut bad) = (0, 0);
        for ((text, &end), want) in self.text.iter().zip(&self.ends).zip(&want) {
            let got = &code[from..end];
            from = end;
            if got.len() != want.len() || got.iter().zip(want).any(|(g, w)| w.is_some_and(|w| w != *g)) {
                bad += 1;
                if bad < 40 {
                    let hex = |b: &[Option<u8>]| b.iter().map(|b| b.map_or("??".into(), |b| format!("{b:02x}"))).collect::<Vec<_>>().join(" ");
                    let got: Vec<_> = got.iter().map(|&b| Some(b)).collect();
                    eprintln!("{text:50} got {:30} want {}", hex(&got), hex(want));
                }
            }
        }
        assert_eq!(bad, 0, "out of {}", self.text.len());
        eprintln!("{} encodings", self.text.len());
        self.assembler(&want);
    }
    /// The same texts through our own assembler, then in Intel's syntax as llvm-mc writes it.
    fn assembler(&self, want: &[Vec<Option<u8>>]) {
        let path = std::env::temp_dir().join(format!("zeus-intel-{}-{}", std::process::id(), self.text.len()));
        std::fs::write(&path, self.text.join("\n") + "\n").unwrap();
        let out = Command::new("llvm-mc").args(["-triple=x86_64-linux-gnu", "-output-asm-variant=1"]).arg(&path).output().unwrap();
        std::fs::remove_file(&path).unwrap();
        let intel = String::from_utf8(out.stdout).unwrap();
        let intel: Vec<&str> = intel.lines().map(|l| l.trim()).filter(|l| !l.is_empty() && !l.starts_with(".intel") && *l != ".text").collect();
        assert_eq!(intel.len(), self.text.len());
        let ctx = zeus_ir::Ctx::default();
        for (is_intel, texts) in [(false, self.text.iter().map(|s| s.as_str()).collect::<Vec<_>>()), (true, intel)] {
            let mut bad = 0;
            for (text, want) in texts.iter().zip(want) {
                let mut a = Asm::new(false);
                // `$` is special in templates.
                let r = inline::assemble(&mut a, &ctx, text.replace('$', "$$").as_bytes(), is_intel, &[]);
                let got = match r {
                    Ok(()) => a.finish(zeus_ir::Sym(0)).map(|c| c.bytes),
                    Err(e) => Err(e),
                };
                let same = got.as_ref().is_ok_and(|g| g.len() == want.len() && g.iter().zip(want).all(|(g, w)| w.is_none_or(|w| w == *g)));
                if !same {
                    bad += 1;
                    if bad < 60 {
                        let want: Vec<String> = want.iter().map(|b| b.map_or("??".into(), |b| format!("{b:02x}"))).collect();
                        eprintln!("{text:50} got {:x?} want {}", got, want.join(" "));
                    }
                }
            }
            assert_eq!(bad, 0, "assembler, intel: {is_intel}, out of {}", texts.len());
        }
    }
}

#[test]
fn integers() {
    let mut t = T::new(false);
    let mems = mems();
    for sz in SIZES {
        let x = suffix(sz);
        for op in Alu::ALL {
            let n = format!("{op:?}").to_lowercase() + x;
            for d in REGS {
                for s in REGS {
                    t.t(format!("{n} {}, {}", r(sz, s), r(sz, d)), |a| a.alu(*op, sz, d, s));
                }
                for v in [0, 1, -1, 127, -128, 128, 0x1234, -0x12345678] {
                    if sz == Size::B && !(-128..128).contains(&v) || sz == Size::W && !(-32768..65536).contains(&v) {
                        continue;
                    }
                    // `and` with a positive immediate is done on 32 bits.
                    let short = *op == Alu::And && sz == Size::Q && v >= 0;
                    let (n, s) = if short { ("andl".into(), Size::D) } else { (n.clone(), sz) };
                    t.t(format!("{n} ${v}, {}", r(s, d)), |a| a.alu_i(*op, sz, d, v));
                }
            }
            for &mm in &mems {
                t.t(format!("{n} {}, {}", m(mm), r(sz, RSI)), |a| a.alu(*op, sz, RSI, mm));
                t.t(format!("{n} {}, {}", r(sz, R9), m(mm)), |a| a.alu_mr(*op, sz, mm, R9));
                t.t(format!("{n} $5, {}", m(mm)), |a| a.alu_i(*op, sz, mm, 5));
                t.t(format!("{n} $100, {}", m(mm)), |a| a.alu_i(*op, sz, mm, 100));
            }
        }
        for d in REGS {
            for s in REGS {
                t.t(format!("test{x} {}, {}", r(sz, s), r(sz, d)), |a| a.test(sz, d, s));
                t.t(format!("mov{x} {}, {}", r(sz, s), r(sz, d)), |a| a.mov_part(sz, d, s));
                t.t(format!("xadd{x} {}, {}", r(sz, s), r(sz, d)), |a| a.xadd(sz, d, s));
            }
            for op in [Un::Not, Un::Neg, Un::Mul, Un::Imul, Un::Div, Un::Idiv, Un::Inc, Un::Dec] {
                t.t(format!("{}{x} {}", format!("{op:?}").to_lowercase(), r(sz, d)), |a| a.un(op, sz, d));
            }
            for op in Shift::ALL {
                let n = format!("{op:?}").to_lowercase();
                t.t(format!("{n}{x} {}", r(sz, d)), |a| a.shift_i(*op, sz, d, 1));
                t.t(format!("{n}{x} $5, {}", r(sz, d)), |a| a.shift_i(*op, sz, d, 5));
                t.t(format!("{n}{x} %cl, {}", r(sz, d)), |a| a.shift_cl(*op, sz, d));
            }
        }
        for v in [0x80, 0x1234, 0x12345678, -5] {
            if sz == Size::B && v > 255 || sz == Size::W && v > 65535 {
                continue;
            }
            for d in FEW {
                let s = if sz == Size::Q && v >= 0 { Size::D } else { sz };
                t.t(format!("test{} ${v}, {}", suffix(s), r(s, d)), |a| a.test_i(sz, d, v));
            }
            t.t(format!("test{x} ${v}, 8(%rdi)"), |a| a.test_i(sz, Mem::base(RDI, 8), v));
        }
        t.t(format!("testb $64, {}", r(Size::B, RDI)), |a| a.test_i(sz, RDI, 64));
        for &mm in &mems {
            t.t(format!("mov{x} {}, {}", m(mm), r(sz, RDI)), |a| a.load(sz, RDI, mm));
            t.t(format!("mov{x} {}, {}", r(sz, R10), m(mm)), |a| a.store(sz, mm, R10));
            t.t(format!("mov{x} $42, {}", m(mm)), |a| a.store_i(sz, mm, 42));
            t.t(format!("test{x} {}, {}", r(sz, RSI), m(mm)), |a| a.test(sz, mm, RSI));
            t.t(format!("not{x} {}", m(mm)), |a| a.un(Un::Not, sz, mm));
            t.t(format!("inc{x} {}", m(mm)), |a| a.un(Un::Inc, sz, mm));
            t.t(format!("sar{x} $3, {}", m(mm)), |a| a.shift_i(Shift::Sar, sz, mm, 3));
            t.t(format!("xchg{x} {}, {}", r(sz, RBP), m(mm)), |a| a.xchg(sz, mm, RBP));
            t.t(format!("xadd{x} {}, {}", r(sz, RBP), m(mm)), |a| a.xadd(sz, mm, RBP));
            t.t(format!("cmpxchg{x} {}, {}", r(sz, RSI), m(mm)), |a| a.cmpxchg(sz, mm, RSI));
        }
    }
    t.t("lock".into(), |a| a.lock());
    t.t("movb %ah, %cl".into(), |a| a.mov_part(Size::B, RCX, AH));
    t.t("movzbl %bh, %ecx".into(), |a| a.movzx(RCX, Size::B, BH));
    t.t("xchgq %r9, %rcx".into(), |a| a.xchg(Size::Q, R9, RCX));
    t.t("cmpxchg8b (%rsi)".into(), |a| a.cmpxchg_pair(false, Mem::base(RSI, 0)));
    t.t("cmpxchg16b 8(%r9)".into(), |a| a.cmpxchg_pair(true, Mem::base(R9, 8)));
    for d in REGS {
        t.t(format!("movl $0, {}", r(Size::D, d)), |a| a.mov_i(d, 0));
        t.t(format!("movl $4294967295, {}", r(Size::D, d)), |a| a.mov_i(d, 0xffff_ffff));
        t.t(format!("movq $-2, {}", r(Size::Q, d)), |a| a.mov_i(d, -2i64 as u64));
        t.t(format!("movabsq $4294967296, {}", r(Size::Q, d)), |a| a.mov_i(d, 1 << 32));
        t.t(format!("pushq {}", r(Size::Q, d)), |a| a.push(d));
        t.t(format!("popq {}", r(Size::Q, d)), |a| a.pop(d));
        t.t(format!("bswapl {}", r(Size::D, d)), |a| a.bswap(Size::D, d));
        t.t(format!("bswapq {}", r(Size::Q, d)), |a| a.bswap(Size::Q, d));
        t.t(format!("callq *{}", r(Size::Q, d)), |a| a.call_rm(d));
        t.t(format!("jmpq *{}", r(Size::Q, d)), |a| a.jmp_rm(d));
        t.t(format!("xorl {0}, {0}", r(Size::D, d)), |a| a.zero(d));
        for cc in Cc::ALL {
            let n = format!("{cc:?}").to_lowercase();
            t.t(format!("set{n} {}", r(Size::B, d)), |a| a.setcc(*cc, d));
            for sz in WIDE {
                t.t(format!("cmov{n}{} {}, {}", suffix(sz), r(sz, d), r(sz, R9)), |a| a.cmov(*cc, sz, R9, d));
            }
        }
    }
    for &mm in &mems {
        t.t(format!("pushq {}", m(mm)), |a| a.push_m(mm));
        t.t(format!("popq {}", m(mm)), |a| a.pop_m(mm));
        t.t(format!("callq *{}", m(mm)), |a| a.call_rm(mm));
        t.t(format!("jmpq *{}", m(mm)), |a| a.jmp_rm(mm));
        t.t(format!("setb {}", m(mm)), |a| a.setcc(Cc::B, mm));
        t.t(format!("clflush {}", m(mm)), |a| a.clflush(mm));
        for (p, n) in [(Prefetch::Nta, "nta"), (Prefetch::T0, "t0"), (Prefetch::T1, "t1"), (Prefetch::T2, "t2"), (Prefetch::W, "w"), (Prefetch::Wt1, "wt1")] {
            t.t(format!("prefetch{n} {}", m(mm)), |a| a.prefetch(p, mm));
        }
        for op in X87m::ALL {
            t.t(format!("{} {}", op.row().0, m(mm)), |a| a.x87_m(*op, mm));
        }
        t.t(format!("ldmxcsr {}", m(mm)), |a| a.mxcsr(true, mm));
        t.t(format!("stmxcsr {}", m(mm)), |a| a.mxcsr(false, mm));
    }
    t.t("pushq $5".into(), |a| a.push_i(5));
    t.t("pushq $500".into(), |a| a.push_i(500));
    for d in REGS {
        for s in REGS.map(Rm::R).into_iter().chain(mems.iter().map(|&m| Rm::M(m))) {
            let o = |sz: Size| match s {
                Rm::R(x) => r(sz, x),
                Rm::M(x) => m(x),
            };
            for (from, to, n) in [(0, 1, "bw"), (0, 2, "bl"), (0, 3, "bq"), (1, 2, "wl"), (1, 3, "wq")] {
                let (from, to) = (SIZES[from], SIZES[to]);
                t.t(format!("movz{n} {}, {}", o(from), r(to, d)), |a| a.movzx_to(to, d, from, s));
                t.t(format!("movs{n} {}, {}", o(from), r(to, d)), |a| a.movsx(to, d, from, s));
            }
            t.t(format!("movslq {}, {}", o(Size::D), r(Size::Q, d)), |a| a.movsx(Size::Q, d, Size::D, s));
            for sz in WIDE {
                let x = suffix(sz);
                t.t(format!("imul{x} {}, {}", o(sz), r(sz, d)), |a| a.imul(sz, d, s));
                t.t(format!("imul{x} $7, {}, {}", o(sz), r(sz, d)), |a| a.imul_i(sz, d, s, 7));
                t.t(format!("imul{x} $700, {}, {}", o(sz), r(sz, d)), |a| a.imul_i(sz, d, s, 700));
                for op in [BitTest::Bt, BitTest::Bts, BitTest::Btr, BitTest::Btc] {
                    let n = format!("{op:?}").to_lowercase();
                    t.t(format!("{n}{x} {}, {}", r(sz, d), o(sz)), |a| a.bt(op, sz, s, d));
                    t.t(format!("{n}{x} $9, {}", o(sz)), |a| a.bt_i(op, sz, s, 9));
                }
                for op in BitScan::ALL {
                    if sz == Size::W && matches!(s, Rm::M(Mem { seg: Seg::Fs, .. })) {
                        continue;
                    }
                    t.t(format!("{}{x} {}, {}", format!("{op:?}").to_lowercase(), o(sz), r(sz, d)), |a| a.scan(*op, sz, d, s));
                }
                for (left, n) in [(true, "shld"), (false, "shrd")] {
                    t.t(format!("{n}{x} $9, {}, {}", r(sz, d), o(sz)), |a| a.shift_double(left, sz, s, d, Some(9)));
                    t.t(format!("{n}{x} %cl, {}, {}", r(sz, d), o(sz)), |a| a.shift_double(left, sz, s, d, None));
                }
                if let Rm::M(mm) = s {
                    t.t(format!("lea{x} {}, {}", m(mm), r(sz, d)), |a| a.lea(sz, d, mm));
                    t.t(format!("movbe{x} {}, {}", m(mm), r(sz, d)), |a| a.movbe_load(sz, d, mm));
                    t.t(format!("movbe{x} {}, {}", r(sz, d), m(mm)), |a| a.movbe_store(sz, mm, d));
                }
            }
            for sz in DQ {
                let x = suffix(sz);
                for op in Bmi::ALL {
                    use Bmi::*;
                    let n = format!("{op:?}").to_lowercase();
                    let text = match op {
                        Andn | Pdep | Pext | Mulx => format!("{n}{x} {}, {}, {}", o(sz), r(sz, R11), r(sz, d)),
                        Bzhi | Bextr | Shlx | Shrx | Sarx => format!("{n}{x} {}, {}, {}", r(sz, R11), o(sz), r(sz, d)),
                        _ => format!("{n}{x} {}, {}", o(sz), r(sz, d)),
                    };
                    t.t(text, |a| a.bmi(*op, sz, d, R11, s));
                }
                t.t(format!("rorx{x} $9, {}, {}", o(sz), r(sz, d)), |a| a.rorx(sz, d, s, 9));
            }
            if !matches!(s, Rm::M(Mem { seg: Seg::Fs, .. })) {
                t.t(format!("crc32b {}, {}", o(Size::B), r(Size::D, d)), |a| a.crc32(Size::B, d, s));
                t.t(format!("crc32w {}, {}", o(Size::W), r(Size::D, d)), |a| a.crc32(Size::W, d, s));
                t.t(format!("crc32l {}, {}", o(Size::D), r(Size::D, d)), |a| a.crc32(Size::D, d, s));
                t.t(format!("crc32q {}, {}", o(Size::Q), r(Size::Q, d)), |a| a.crc32(Size::Q, d, s));
            }
        }
    }
    for i in 0..8 {
        for op in X87::ALL {
            let n = op.row().0;
            let text = match op {
                X87::FaddTo | X87::FmulTo | X87::FsubTo | X87::FsubrTo | X87::FdivTo | X87::FdivrTo => format!("{n} %st, %st({i})"),
                X87::Fadd | X87::Fmul | X87::Fsub | X87::Fsubr | X87::Fdiv | X87::Fdivr => format!("{n} %st({i}), %st"),
                X87::Fucomi | X87::Fucomip | X87::Fcomi | X87::Fcomip => format!("{n} %st({i}), %st"),
                _ if n.starts_with("fcmov") => format!("{n} %st({i}), %st"),
                _ if n.ends_with('p') && op.row().2 == 0xde => format!("{n} %st, %st({i})"),
                _ => format!("{n} %st({i})"),
            };
            // %st, %st(0) is encoded as %st(0), %st: the same operation.
            if i != 0 || op.row().2 != 0xdc {
                t.t(text, |a| a.x87(*op, i));
            }
        }
    }
    for op in X87z::ALL {
        t.t(op.row().0.into(), |a| a.x87_z(*op));
    }
    for f in Fixed::ALL {
        let n = format!("{f:?}").to_lowercase();
        t.t(if *f == Fixed::Ret { "retq".into() } else { n }, |a| a.fixed(*f));
    }
    t.t("retq $8".into(), |a| a.ret_i(8));
    for (i, sz) in SIZES.into_iter().enumerate() {
        t.t(format!("rep movs{}", suffix(sz)), |a| a.rep_movs(SIZES[i]));
        t.t(format!("rep stos{}", suffix(sz)), |a| a.rep_stos(SIZES[i]));
    }
    // "rep x" counts as two instructions for llvm-mc.
    let (mut text, mut ends) = (vec![], vec![]);
    for (s, e) in t.text.iter().zip(&t.ends) {
        if let Some(s) = s.strip_prefix("rep ") {
            let n = e - if s.ends_with('b') || s.ends_with('l') { 1 } else { 2 };
            text.push("rep".to_string());
            ends.push(n);
            text.push(s.into());
        } else {
            text.push(s.clone());
        }
        ends.push(*e);
    }
    (t.text, t.ends) = (text, ends);
    t.check();
}

/// AT&T text of a vector instruction. `ops`: operands, destination first.
fn vtext(op: V, vex: bool, ops: &[String]) -> String {
    let row = op.row();
    let mut n = if vex && !row.flags.has(vec::VFl::N) && !row.flags.has(vec::VFl::L) { format!("v{}", row.name) } else { row.name.to_string() };
    if row.name.starts_with("vpdp") {
        n = format!("{{vex}} {n}");
    }
    format!("{n} {}", ops.iter().rev().cloned().collect::<Vec<_>>().join(", "))
}

fn vectors(vex: bool) {
    use vec::VFl;
    let mut t = T::new(vex);
    let mems = [Mem::base(RAX, 0), Mem::new(R8, R9, 8, -4), Mem::base(RBP, 0x1000), Mem::new(RSP, R12, 2, 8)];
    let regs = [XMM0, XMM3, XMM9, XMM15];
    for &op in V::ALL {
        let row = op.row();
        let f = row.flags;
        if !vex && f.has(VFl::N) || vex && f.has(VFl::L) {
            continue;
        }
        let gsize = if f.has(VFl::W1) { Size::Q } else { Size::D };
        for y in [false, true] {
            if y && (row.feat_y == zeus_ir::Feat::NONE || !vex) || !y && f.has(VFl::YO) {
                continue;
            }
            // Names of the operands, as the flags describe them.
            let dst = |x: Reg| if f.has(VFl::GR) { r(gsize, x) } else { vr(y && !f.has(VFl::DX), x) };
            let src = |x: Rm| match x {
                Rm::M(x) => m(x),
                Rm::R(x) if f.has(VFl::GM) => r(gsize, x),
                Rm::R(x) => vr(y && !f.any(VFl::RX | VFl::H | VFl::HS), x),
            };
            let greg = |x: Reg| if x.hw() < 8 { [RAX, RDI][x.hw() as usize & 1] } else { [R8, R15][x.hw() as usize & 1] };
            let mut name = op;
            // AT&T needs a size where the operands do not tell it.
            let fix = |s: String, mem: bool| -> String {
                let mut s = s;
                if f.has(VFl::DX) && mem && vex {
                    let (n, rest) = s.split_once(' ').unwrap();
                    s = format!("{n}{} {rest}", if y { "y" } else { "x" });
                } else if row.name.starts_with("cvtsi2s") {
                    let (n, rest) = s.split_once(' ').unwrap();
                    s = format!("{n}{} {rest}", suffix(gsize));
                }
                s
            };
            let _ = &mut name;
            let rms: Vec<Rm> = if f.has(VFl::MO) { vec![] } else { regs.map(|x| Rm::R(if f.has(VFl::GM) { greg(x) } else { x })).to_vec() };
            let rms: Vec<Rm> = if f.has(VFl::RO) { rms } else { rms.into_iter().chain(mems.map(Rm::M)).collect() };
            let imm = |s: String| {
                let (n, rest) = match s.strip_prefix("{vex} ") {
                    Some(_) => unreachable!(),
                    None => s.split_once(' ').unwrap(),
                };
                format!("{n} $5, {rest}")
            };
            if f.has(VFl::GA) {
                for d in [XMM1, XMM10] {
                    for (b, i) in [(RAX, XMM2), (R12, XMM11), (RBP, XMM4)] {
                        let mem = Mem::new(b, i, 4, 8);
                        let text = format!("8({},{},4)", r(Size::Q, b), vr(y && !f.has(VFl::HX), i));
                        let dn = |x| vr(y && !f.has(VFl::HD), x);
                        t.t(vtext(op, vex, &[dn(d), text, dn(XMM7)]), |a| a.v_gather(op, y, d, mem, XMM7));
                    }
                }
                continue;
            }
            if f.has(VFl::SH) {
                for d in regs {
                    for s in regs {
                        if vex {
                            t.t(imm(vtext(op, vex, &[dst(d), dst(s)])), |a| a.v_shift_i(op, y, d, s, 5));
                        }
                    }
                    if !vex {
                        t.t(imm(vtext(op, vex, &[dst(d)])), |a| a.v_shift_i(op, y, d, d, 5));
                    }
                }
                continue;
            }
            if f.has(VFl::B) {
                for d in regs {
                    for &s in &rms {
                        if vex {
                            t.t(vtext(op, vex, &[dst(d), dst(XMM8), src(s), dst(XMM12)]), |a| a.v_blend(op, y, d, XMM8, s, XMM12));
                        } else {
                            t.t(vtext(op, vex, &[dst(d), src(s), dst(XMM0)]), |a| a.v_blend(op, y, d, d, s, XMM0));
                        }
                    }
                }
                continue;
            }
            // Which of the shapes exist, from what the manual says of each name.
            let n = row.name.trim_start_matches('v');
            let one = |l: &[&str]| l.iter().any(|p| n.starts_with(p));
            let scalar_move = matches!(op, V::Movss | V::Movsd);
            let two = one(&[
                "mova", "movu", "movdq", "movsh", "movsl", "movdd", "lddqu", "movmsk", "pmovmsk", "pmovsx", "pmovzx", "sqrtp", "rcpp",
                "rsqrtp", "ucomi", "comi", "round", "cvtp", "cvtdq", "cvtt", "cvtss2si", "cvtsd2si", "pabs", "phmin", "ptest", "pshufd",
                "pshufhw", "pshuflw", "pcmpestr", "pcmpistr", "aesimc", "aeskey", "broadcast", "pbroadcast", "testp", "permq", "permpd",
                "maskmovdqu", "movntdqa", "movd", "movq", "sha1msg", "sha256msg", "sha1nex", "sha256rnd", "sha1rnd",
            ]) && !matches!(op, V::Roundss | V::Roundsd)
                || matches!(op, V::VpermilpsI | V::VpermilpdI | V::Pextrw2)
                || !vex;
            if !f.has(VFl::ST) {
                for d in regs {
                    for &s in &rms {
                        let mem = matches!(s, Rm::M(_));
                        let d = if f.has(VFl::GR) { greg(d) } else { d };
                        let i = f.has(VFl::I);
                        if two || scalar_move && mem {
                            let mut ops = vec![dst(d), src(s)];
                            if op == V::Sha256rnds2 {
                                ops.push("%xmm0".into());
                            }
                            let text = fix(vtext(op, vex, &ops), mem);
                            if i {
                                t.t(imm(text), |a| if vex || f.has(VFl::L) { a.v2i(op, y, d, s, 5) } else { a.vi(op, y, d, d, s, 5) });
                            } else {
                                t.t(text, |a| if vex || row.store.1 != 0 && (mem || !scalar_move) { a.v2(op, y, d, s) } else { a.v(op, y, d, d, s) });
                            }
                        } else {
                            for s1 in [XMM2, XMM13] {
                                let text = fix(vtext(op, vex, &[dst(d), dst(s1), src(s)]), mem);
                                if i {
                                    t.t(imm(text), |a| a.vi(op, y, d, s1, s, 5));
                                } else {
                                    t.t(text, |a| a.v(op, y, d, s1, s));
                                }
                            }
                        }
                    }
                }
            }
            if row.store.1 != 0 {
                for s in regs {
                    for &d in &mems {
                        let ops = [m(d), vr(y, s)];
                        if f.has(VFl::I) {
                            t.t(imm(vtext(op, vex, &ops)), |a| a.v_store_i(op, y, d, s, 5));
                        } else if f.has(VFl::MM) {
                            t.t(vtext(op, vex, &[m(d), vr(y, XMM9), vr(y, s)]), |a| a.v_mask_store(op, y, d, XMM9, s));
                        } else {
                            t.t(vtext(op, vex, &ops), |a| a.v_store(op, y, d, s));
                        }
                    }
                    if f.has(VFl::GM) && !f.has(VFl::I) {
                        t.t(vtext(op, vex, &[r(gsize, greg(s)), vr(y, s)]), |a| a.v_store(op, y, greg(s), s));
                    } else if f.has(VFl::GM) && op != V::Pextrw {
                        t.t(imm(vtext(op, vex, &[r(gsize, greg(s)), vr(y, s)])), |a| a.v_store_i(op, y, greg(s), s, 5));
                    } else if f.has(VFl::HS) {
                        t.t(imm(vtext(op, vex, &[vr(false, XMM6), vr(y, s)])), |a| a.v_store_i(op, y, XMM6, s, 5));
                    }
                }
            }
        }
    }
    t.check();
}

#[test]
fn sse() {
    vectors(false);
}
#[test]
fn avx() {
    vectors(true);
}
