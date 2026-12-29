//! A whole object written by hand with the public API, linked by each linker there is with C++ that checks it.
use std::path::PathBuf;
use std::process::Command;
use zeus_ir::*;
use zeus_obj::{Mem, *};

const CPP: &str = r#"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#define CHECK(x) do { if (!(x)) { printf("line %d: %s\n", __LINE__, #x); exit(1); } } while (0)
extern "C" {
int pick(int);
int catcher(void (*)(int), int);
int guarded(void (*)(int), int);
int call_local(int);
extern const char* names[];
extern int counter, zeroed[100], aliased, comm;
extern thread_local int tls_var;
int read_tls();
int read_tls_gd();
int through_got();
int no_weak();
int resolved();
int long_jumps(int);
int external = 77;
extern int cleaned;
int cleaned = 0;
void note_cleanup(int n) { cleaned += n; }
extern const long blockaddr[];
float consts(float);
}
void thrower(int n) { if (n == 1) throw 5; if (n == 2) throw 2.5; if (n == 3) throw "x"; }
struct Unknown {};
void other(int) { throw Unknown(); }
int main() {
    CHECK(pick(0) == 10 && pick(1) == 20 && pick(2) == 30 && pick(3) == 20 && pick(4) == -1 && pick(-5) == -1);
    CHECK(catcher(thrower, 0) == 0);
    CHECK(catcher(thrower, 1) == 5);
    CHECK(catcher(thrower, 2) == -2);
    CHECK(catcher(thrower, 3) == -3);
    CHECK(catcher(other, 0) == -3);
    CHECK(guarded(thrower, 0) == 1 && cleaned == 0);
    try { guarded(thrower, 1); CHECK(false); } catch (int n) { CHECK(n == 5); }
    CHECK(cleaned == 3);
    CHECK(call_local(4) == 47);
    CHECK(!strcmp(names[0], "zero") && !strcmp(names[1], "one") && !strcmp(names[2], "ne"));
    CHECK(counter == 1234 + 1);  // the constructor ran
    CHECK(zeroed[99] == 0 && &aliased == &counter + 1);
    comm = 3;
    CHECK(tls_var == 99 && read_tls() == 99 && read_tls_gd() == 99);
    tls_var = 5;
    CHECK(read_tls() == 5 && read_tls_gd() == 5);
    CHECK(through_got() == 77);
    CHECK(no_weak() == 1);
    CHECK(resolved() == 42);
    CHECK(long_jumps(0) == 1 && long_jumps(1) == 2 && long_jumps(2) == 0);
    CHECK(blockaddr[0] == (long)&pick || blockaddr[0] > (long)&pick);
    CHECK(consts(2.0f) == 2.0f * 1.5f + 0.25f);
    puts("ok");
}
"#;

struct B {
    m: Module,
    a: Asm,
    codes: Vec<Code>,
}

impl B {
    fn sym(&mut self, name: &str, kind: SymKind) -> Sym {
        let name = self.m.ctx.str(name.as_bytes());
        self.m.ctx.add_sym(Symbol::new(name, kind))
    }
    fn decl(&mut self, name: &str) -> Sym {
        let sig = self.m.ctx.sig(Sig::default());
        self.sym(name, SymKind::Func { sig, body: None, attrs: FnAttr::NONE })
    }
    fn func(&mut self, name: &str) -> Sym {
        let sig = self.m.ctx.sig(Sig::default());
        self.sym(name, SymKind::Func { sig, body: Some(0), attrs: FnAttr::NONE })
    }
    fn data(&mut self, name: &str, bytes: &[u8], relocs: &[DataReloc], constant: bool) -> Sym {
        let c = &mut self.m.ctx;
        let (off, r) = (c.data.len(), c.relocs.len() as u32);
        c.data.extend_from_slice(bytes);
        c.relocs.extend_from_slice(relocs);
        let init = Init::Bytes { off, relocs: (r, r + relocs.len() as u32) };
        self.sym(name, SymKind::Data { size: bytes.len() as u64, init, constant })
    }
    fn s(&mut self, s: Sym) -> &mut Symbol {
        &mut self.m.ctx.syms[s.0 as usize]
    }
    fn finish(&mut self, s: Sym) {
        self.a.uwtable = true;
        let c = self.a.finish(s).unwrap();
        self.codes.push(c);
    }
    fn frame(&mut self) {
        self.a.push(RBX);
        self.a.cfi(Cfi::CfaOffset(16));
        self.a.cfi(Cfi::Save(RBX, -16));
    }
    fn leave(&mut self) {
        self.a.cfi(Cfi::Remember);
        self.a.pop(RBX);
        self.a.cfi(Cfi::CfaOffset(8));
        self.a.ret();
        self.a.cfi(Cfi::Recall);
    }
}

fn build() -> B {
    let mut b = B { m: Module::default(), a: Asm::new(false), codes: vec![] };
    let abs = |at, sym, addend| DataReloc { at, sym, addend, kind: DataRelocKind::Abs64 };

    // int pick(int n): a switch through a table.
    let pick = b.func("pick");
    let a = &mut b.a;
    let l: Vec<Label> = (0..4).map(|_| a.label()).collect();
    a.alu_i(Alu::Cmp, Size::D, RDI, 3);
    a.jcc(Cc::A, l[3]);
    a.mov(Size::D, RDI, RDI);
    let t = a.jump_table(TableKind::Rel32, [l[0], l[1], l[2], l[1]]);
    a.lea(Size::Q, RCX, t);
    a.movsx(Size::Q, RAX, Size::D, Mem::new(RCX, RDI, 4, 0));
    a.alu(Alu::Add, Size::Q, RAX, RCX);
    a.jmp_rm(RAX);
    for (i, v) in [10, 20, 30, -1i64].iter().enumerate() {
        a.align_to(4, 15);
        a.bind(l[i]);
        if i == 1 {
            a.export_block(Block(7), l[1]);
        }
        a.mov_i(RAX, *v as u64);
        a.ret();
    }
    b.finish(pick);
    b.data("blockaddr", &[0; 8], &[DataReloc { at: 0, sym: pick, addend: 7, kind: DataRelocKind::Block64 }], true);

    // int catcher(void (*f)(int), int n) { try { f(n); return 0; } catch (int x) { return x; } catch (double) { return -2; } catch (...) { return -3; } }
    let (pers, begin, end, resume) =
        (b.decl("__gxx_personality_v0"), b.decl("__cxa_begin_catch"), b.decl("__cxa_end_catch"), b.decl("_Unwind_Resume"));
    let (int, double) = (b.sym("_ZTIi", SymKind::Data { size: 0, init: Init::Extern, constant: true }), b.sym("_ZTId", SymKind::Data { size: 0, init: Init::Extern, constant: true }));
    let catcher = b.func("catcher");
    b.frame();
    let sig = b.m.ctx.sig(Sig::default());
    let mut f = Func::new(&b.m.ctx, catcher, sig);
    let (ti, td, null) = (f.sym_addr(int, 0), f.sym_addr(double, 0), f.iconst(Ty::PTR, 0));
    let clauses = f.add_extra(&[0, ti.0, 0, td.0, 0, null.0]);
    let lp = f.detached(Inst::new(Op::LandingPad, Ty::VOID, clauses, 3, 0));
    b.a.personality = Some(pers);
    let action = b.a.eh.landing_pad(&f, lp).unwrap();
    let (idi, idd) = (b.a.eh.type_id(Some(int)), b.a.eh.type_id(Some(double)));
    let (pad, notint, notdouble, done) = (b.a.label(), b.a.label(), b.a.label(), b.a.label());
    b.a.mov(Size::Q, RAX, RDI);
    b.a.mov(Size::D, RDI, RSI);
    let from = b.a.here();
    b.a.call_rm(RAX);
    b.a.call_site(from, Some((pad, action)));
    b.a.zero(RAX);
    b.leave();
    b.a.bind(pad);
    b.a.mov(Size::Q, RDI, RAX);
    b.a.mov(Size::D, RBX, RDX);
    b.a.call(begin);
    b.a.alu_i(Alu::Cmp, Size::D, RBX, idi);
    b.a.jcc(Cc::Ne, notint);
    b.a.load(Size::D, RBX, Mem::base(RAX, 0));
    b.a.jmp(done);
    b.a.bind(notint);
    b.a.alu_i(Alu::Cmp, Size::D, RBX, idd);
    b.a.mov_i(RBX, -2i64 as u64);
    b.a.jcc(Cc::E, done);
    b.a.bind(notdouble);
    b.a.mov_i(RBX, -3i64 as u64);
    b.a.bind(done);
    b.a.call(end);
    b.a.mov(Size::D, RAX, RBX);
    b.leave();
    b.finish(catcher);

    // int guarded(f, n) { f(n); return 1; } with a cleanup.
    let guarded = b.func("guarded");
    let note = b.decl("note_cleanup");
    b.frame();
    b.a.personality = Some(pers);
    let pad = b.a.label();
    b.a.mov(Size::Q, RAX, RDI);
    b.a.mov(Size::D, RDI, RSI);
    let from = b.a.here();
    b.a.call_rm(RAX);
    b.a.call_site(from, Some((pad, 0)));
    b.a.mov_i(RAX, 1);
    b.leave();
    b.a.bind(pad);
    b.a.mov(Size::Q, RBX, RAX);
    b.a.mov_i(RDI, 3);
    b.a.call(note);
    b.a.mov(Size::Q, RDI, RBX);
    let from = b.a.here();
    b.a.call(resume);
    b.a.call_site(from, None);
    b.finish(guarded);

    // static int local(int n) { return n + 43; }, called directly.
    let local = b.func("local");
    b.s(local).linkage = Linkage::Internal;
    b.a.lea(Size::D, RAX, Mem::base(RDI, 43));
    b.a.ret();
    b.finish(local);
    let call_local = b.func("call_local");
    b.a.jmp_to(RelTarget::Sym(local));
    b.finish(call_local);

    // Strings, pointers to them, plain data.
    let strs: Vec<Sym> = ["zero", "one"]
        .iter()
        .map(|s| {
            let v = b.data(&format!(".L.str.{s}"), format!("{s}\0").as_bytes(), &[], true);
            b.s(v).linkage = Linkage::Private;
            b.s(v).unnamed_addr = true;
            v
        })
        .collect();
    b.data("names", &[0; 24], &[abs(0, strs[0], 0), abs(8, strs[1], 0), abs(16, strs[1], 1)], false);
    let counter = b.data("counter", &[0xd2, 4, 0, 0, 0, 0, 0, 0], &[], false);
    b.s(counter).align = 2;
    b.s(counter).visibility = Visibility::Protected;
    b.sym("zeroed", SymKind::Data { size: 400, init: Init::Zero, constant: false });
    b.sym("aliased", SymKind::Alias { target: counter, offset: 4 });
    let comm = b.sym("comm", SymKind::Data { size: 4, init: Init::Zero, constant: false });
    b.s(comm).linkage = Linkage::Common;
    b.s(comm).align = 2;
    let ctor = b.func("ctor");
    b.s(ctor).linkage = Linkage::Internal;
    b.a.alu_i(Alu::Add, Size::D, Mem::sym(counter, 0), 1);
    b.a.ret();
    b.finish(ctor);
    b.m.ctx.ctors.push((65535, ctor, None));
    b.m.ctx.ctors.push((101, local, None));

    // Thread-local storage, initial-exec and general-dynamic.
    let tls = b.data("tls_var", &[99, 0, 0, 0], &[], false);
    b.s(tls).tls = Tls::GeneralDynamic;
    b.s(tls).align = 2;
    let f = b.func("read_tls");
    b.a.load(Size::Q, RAX, Mem::of(MemKind::GotTpOff, tls.0, 0));
    b.a.load(Size::D, RAX, Mem::base(RAX, 0).seg(Seg::Fs));
    b.a.ret();
    b.finish(f);
    let f = b.func("read_tls_gd");
    b.frame();
    b.a.tls_general_dynamic(tls);
    b.a.load(Size::D, RAX, Mem::base(RAX, 0));
    b.leave();
    b.finish(f);

    let ext = b.sym("external", SymKind::Data { size: 4, init: Init::Extern, constant: false });
    let f = b.func("through_got");
    b.a.load(Size::Q, RAX, Mem::got(ext));
    b.a.load(Size::D, RAX, Mem::base(RAX, 0));
    b.a.ret();
    b.finish(f);
    let weak = b.decl("not_there_at_all");
    b.s(weak).linkage = Linkage::ExternWeak;
    let f = b.func("no_weak");
    b.a.zero(RCX);
    b.a.alu_i(Alu::Cmp, Size::Q, Mem::got(weak), 0);
    b.a.setcc(Cc::E, RCX);
    b.a.mov(Size::D, RAX, RCX);
    b.a.ret();
    b.finish(f);

    let target = b.func("resolved_target");
    b.s(target).linkage = Linkage::Internal;
    b.a.mov_i(RAX, 42);
    b.a.ret();
    b.finish(target);
    let resolver = b.func("resolver");
    b.s(resolver).linkage = Linkage::Internal;
    b.a.lea(Size::Q, RAX, Mem::sym(target, 0));
    b.a.ret();
    b.finish(resolver);
    b.sym("resolved", SymKind::IFunc { resolver });

    // Jumps of both sizes around the limit.
    let f = b.func("long_jumps");
    let a = &mut b.a;
    let (one, two, out) = (a.label(), a.label(), a.label());
    a.test(Size::D, RDI, RDI);
    a.jcc(Cc::E, one);
    a.alu_i(Alu::Cmp, Size::D, RDI, 1);
    a.jcc(Cc::E, two);
    a.zero(RAX);
    a.jmp(out);
    a.nop(300);
    a.bind(one);
    a.mov_i(RAX, 1);
    a.jmp(out);
    a.align_to(6, 63);
    a.bind(two);
    a.mov_i(RAX, 2);
    a.bind(out);
    a.ret();
    b.finish(f);

    let f = b.func("consts");
    let k = b.a.constant(&1.5f32.to_le_bytes());
    b.a.v(V::Mulss, false, XMM0, XMM0, k);
    let k = b.a.constant(&0.25f32.to_le_bytes());
    b.a.v(V::Addss, false, XMM0, XMM0, k);
    let k = b.a.constant(&[7; 16]);
    b.a.v2(V::Movaps, false, XMM1, k);
    b.a.ret();
    b.finish(f);

    // A comdat function with everything that must follow it, also in the C++ side of a real program.
    let name = b.m.ctx.str(b"inline_fn");
    b.m.ctx.comdats.push((name, ComdatKind::Any));
    let f = b.func("inline_fn");
    b.s(f).comdat = 1;
    b.s(f).linkage = Linkage::LinkOnceOdr;
    b.s(f).visibility = Visibility::Hidden;
    let l = b.a.label();
    let t = b.a.jump_table(TableKind::Rel32, [l, l]);
    b.a.lea(Size::Q, RAX, t);
    b.a.bind(l);
    b.a.ret();
    b.finish(f);
    b
}

fn run(cmd: &mut Command) -> Option<String> {
    let out = cmd.output().ok()?;
    let text = format!("{}{}", String::from_utf8_lossy(&out.stdout), String::from_utf8_lossy(&out.stderr));
    assert!(out.status.success(), "{cmd:?}: {text}");
    Some(text)
}

#[test]
fn links_and_runs() {
    let dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("object");
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("main.cpp"), CPP).unwrap();
    if Command::new("g++").arg("--version").output().is_err() {
        return eprintln!("g++ not found: skipped");
    }
    run(Command::new("g++").current_dir(&dir).args(["-c", "-O1", "-fPIC", "main.cpp", "-o", "main.o"]));
    let b = build();
    let target = Target::default();
    for sections in [false, true] {
        let opt = Options { function_sections: sections, data_sections: sections };
        // Twice, to have the comdat twice.
        let bytes = write_object(&b.m.ctx, &target, &opt, &b.codes, &[]).unwrap();
        let obj = format!("zeus{}.o", sections as u8);
        std::fs::write(dir.join(&obj), bytes).unwrap();
        if let Some(text) = run(Command::new("llvm-readelf").current_dir(&dir).args(["-a", "-W", &obj])) {
            assert!(!text.contains("warning") && !text.contains("error"), "{text}");
        }
        if let Some(text) = run(Command::new("llvm-dwarfdump").current_dir(&dir).args(["--eh-frame", &obj])) {
            assert!(!text.contains("error"), "{text}");
        }
        for ld in ["bfd", "lld", "mold"] {
            let found = Command::new(if ld == "bfd" { "ld".into() } else { format!("ld.{ld}") }).arg("--version").output().is_ok();
            if !found {
                eprintln!("no {ld}");
                continue;
            }
            for args in [&["-pie"][..], &["-no-pie"], &["-pie", "-Wl,--gc-sections"]] {
                let exe = format!("t-{ld}");
                run(Command::new("g++").current_dir(&dir).args(["main.o", &obj, "-o", &exe, &format!("-fuse-ld={ld}")]).args(args));
                let out = run(&mut Command::new(dir.join(&exe))).unwrap();
                assert_eq!(out, "ok\n", "{ld} {args:?}");
            }
            run(Command::new("g++").current_dir(&dir).args(["-shared", "main.o", &obj, "-o", "t.so", &format!("-fuse-ld={ld}")]));
        }
    }
}

/// More sections than 16 bits can count: numbers go to the places ELF has for that.
#[test]
fn many_sections() {
    let mut b = B { m: Module::default(), a: Asm::new(false), codes: vec![] };
    let ext = b.decl("outside");
    let n = 35_000;
    for i in 0..n {
        let f = b.func(&format!("f{i}"));
        b.a.alu_i(Alu::Add, Size::D, RDI, i);
        b.a.jmp_to(RelTarget::Sym(ext));
        b.finish(f);
    }
    let start = std::time::Instant::now();
    let bytes = write_object(&b.m.ctx, &Target::default(), &Options { function_sections: true, data_sections: true }, &b.codes, &[]).unwrap();
    eprintln!("{} MB in {:?}", bytes.len() >> 20, start.elapsed());
    let dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("sections");
    std::fs::create_dir_all(&dir).unwrap();
    std::fs::write(dir.join("many.o"), bytes).unwrap();
    std::fs::write(dir.join("m.c"), "int f0(int), f34999(int); int outside(int x) { return x; } int main() { return f0(1) != 1 || f34999(1) != 35000; }").unwrap();
    if Command::new("gcc").arg("--version").output().is_err() {
        return;
    }
    for ld in ["bfd", "lld", "mold"] {
        if Command::new(format!("ld.{ld}")).arg("--version").output().is_err() {
            continue;
        }
        let exe = format!("many-{ld}");
        run(Command::new("gcc").current_dir(&dir).args(["-w", "m.c", "many.o", "-o", &exe, &format!("-fuse-ld={ld}")]));
        run(&mut Command::new(dir.join(&exe)));
    }
}
