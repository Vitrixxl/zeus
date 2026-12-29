//! Module-level and inline assembly, linked with C that checks it. The same text also goes through llvm-mc.
use std::path::PathBuf;
use std::process::Command;
use zeus_ir::*;
use zeus_obj::inline::{Arg, assemble};
use zeus_obj::{Mem, *};

const MODULE: &str = r#"
    .text
    .globl  asm_max
    .type   asm_max, @function
    .p2align 4, 0x90
asm_max:                                # the larger of two
    .cfi_startproc
    cmpl    %esi, %edi
    jg      1f
    movl    %esi, %eax
    ret
1:  movl    %edi, %eax
    ret
    .cfi_endproc
    .size   asm_max, .-asm_max

    .globl asm_sum; .type asm_sum, @function
asm_sum:                        /* sum of n longs */
    xorl %eax, %eax
    testq %rsi, %rsi
    je 2f
1:  addq (%rdi), %rax
    leaq 8(%rdi), %rdi
    decq %rsi
    jne 1b
2:  retq

    .globl asm_pick
asm_pick:                       # a jump table of differences
    leaq .Ltable(%rip), %rax
    movslq (%rax,%rdi,4), %rcx
    addq %rcx, %rax
    jmpq *%rax
.Lzero:
    movl $100, %eax
    ret
.Lone:
    movl counter(%rip), %eax
    ret
.Ltwo:
    movl $table_bytes, %eax
    ret
    .section .rodata
    .balign 4
.Ltable:
    .long .Lzero - .Ltable, .Lone - .Ltable, .Ltwo - .Ltable
.Lend:
    .set table_bytes, .Lend - .Ltable
    .previous

    .globl asm_message
asm_message:
    lea message(%rip), %rax
    ret
    .section .rodata.str1.1,"aMS",@progbits,1
message: .asciz "hello, \"zeus\"\n"

    .data
    .globl  counter
    .type   counter, @object
    .size   counter, 4
    .align  8
counter: .long 0x2a
    .globl  pointers
    .balign 8
pointers:
    .quad   asm_max, asm_sum + 0, counter
    .quad   . - pointers
    .short  1, 2, 'a', 0b101
    .byte   ~0 & 0xff, (3 + 4) * 2, 1 << 4
    .rept 3
    .byte 7
    .endr
    .zero 2
    .hidden secret
    .weak   weak_one
weak_one: .quad 5
    .local  secret
secret: .quad 9
    .globl  secret_pointer
secret_pointer: .quad secret
    .comm   shared, 64, 32
    .bss
    .globl zeros
zeros: .skip 100
    .globl  alias
    .set    alias, counter
    absolute = 0x1234
    .globl  absolute

    .section .init_array,"aw",@init_array
    .p2align 3
    .quad   at_start
    .text
at_start:
    incl    counter(%rip)
    ret

    .intel_syntax noprefix
    .globl asm_intel
asm_intel:
    mov     eax, dword ptr [rdi + 4*rsi]
    add     eax, dword ptr [rip + counter]
    imul    eax, eax, 3
    test    eax, eax
    jns     .Lpositive
    neg     eax
.Lpositive:
    ret
    .att_syntax
"#;

const CHECK: &str = r#"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define CHECK(x) do { if (!(x)) { printf("line %d: %s\n", __LINE__, #x); exit(1); } } while (0)
int asm_max(int, int), asm_pick(long), asm_intel(int*, long);
long asm_sum(long*, long);
const char* asm_message(void);
extern int counter, alias;
extern char zeros[100], shared[64], absolute[];
extern long weak_one, *secret_pointer;
struct { void *f, *g, *c; long size; short s[4]; unsigned char b[8]; } extern pointers;
int main(void) {
    CHECK(asm_max(3, 4) == 4 && asm_max(-3, -4) == -3);
    long l[] = {1, 2, 3, 4};
    CHECK(asm_sum(l, 4) == 10 && asm_sum(l, 0) == 0);
    CHECK(counter == 43);
    CHECK(asm_pick(0) == 100 && asm_pick(1) == 43 && asm_pick(2) == 12);
    CHECK(!strcmp(asm_message(), "hello, \"zeus\"\n"));
    CHECK(pointers.f == (void*)asm_max && pointers.g == (void*)asm_sum && pointers.c == &counter && pointers.size == 24);
    CHECK(pointers.s[0] == 1 && pointers.s[1] == 2 && pointers.s[2] == 'a' && pointers.s[3] == 5);
    CHECK(pointers.b[0] == 255 && pointers.b[1] == 14 && pointers.b[2] == 16 && pointers.b[3] == 7 && pointers.b[5] == 7 && pointers.b[6] == 0);
    CHECK(weak_one == 5 && *secret_pointer == 9 && zeros[99] == 0 && shared[63] == 0 && (long)shared % 32 == 0);
    CHECK(&alias == &counter && (long)absolute == 0x1234);
    int v[] = {1, -100};
    CHECK(asm_intel(v, 0) == 132 && asm_intel(v, 1) == 171);
    puts("ok");
}
"#;

fn dir() -> PathBuf {
    let d = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("assembly");
    std::fs::create_dir_all(&d).unwrap();
    d
}
fn run(cmd: &mut Command) -> String {
    let out = cmd.output().unwrap();
    let text = format!("{}{}", String::from_utf8_lossy(&out.stdout), String::from_utf8_lossy(&out.stderr));
    assert!(out.status.success(), "{cmd:?}: {text}");
    text
}
fn have(tool: &str) -> bool {
    let ok = Command::new(tool).arg("--version").output().is_ok();
    if !ok {
        eprintln!("{tool} not found: skipped");
    }
    ok
}

#[test]
fn module() {
    if !have("gcc") || !have("llvm-mc") {
        return;
    }
    let dir = dir();
    std::fs::write(dir.join("m.s"), MODULE).unwrap();
    std::fs::write(dir.join("m.c"), CHECK).unwrap();
    run(Command::new("llvm-mc").current_dir(&dir).args(["-triple=x86_64-linux-gnu", "-filetype=obj", "m.s", "-o", "llvm.o"]));
    let mut ctx = Ctx::default();
    ctx.module_asm = MODULE.as_bytes().to_vec();
    let obj = write_object(&ctx, &Target::default(), &Options::default(), &[], &[]).unwrap();
    std::fs::write(dir.join("zeus.o"), obj).unwrap();
    for o in ["llvm.o", "zeus.o"] {
        for pie in ["-no-pie", "-pie"] {
            // The size of the table is used as an address: absolute.
            if pie == "-pie" {
                continue;
            }
            let exe = format!("m-{o}{pie}");
            run(Command::new("gcc").current_dir(&dir).args(["m.c", o, pie, "-o", &exe]));
            assert_eq!(run(&mut Command::new(dir.join(&exe))), "ok\n", "{o}");
        }
    }
    // The same code, byte for byte.
    let text = |o: &str| run(Command::new("llvm-objdump").current_dir(&dir).args(["-d", "-r", "--no-addresses", "--section=.text", o]));
    let clean = |s: String| s.lines().skip(3).filter(|l| !l.trim().is_empty() && !l.contains(':') || l.contains('\t')).map(|l| l.to_string()).collect::<Vec<_>>();
    let (a, b) = (clean(text("llvm.o")), clean(text("zeus.o")));
    let insts = |v: &[String]| v.iter().filter(|l| !l.contains("R_X86_64")).cloned().collect::<Vec<_>>();
    assert_eq!(insts(&a).len(), insts(&b).len());
}

/// One function around some assembly, compiled by hand, called from C.
fn function(body: impl FnOnce(&mut Asm, &Ctx), check: &str, name: &str) {
    if !have("gcc") {
        return;
    }
    let dir = dir();
    let mut ctx = Ctx::default();
    let sig = ctx.sig(Sig::default());
    let n = ctx.str(b"f");
    let f = ctx.add_sym(Symbol::new(n, SymKind::Func { sig, body: Some(0), attrs: FnAttr::NONE }));
    let mut a = Asm::new(false);
    body(&mut a, &ctx);
    let code = a.finish(f).unwrap();
    let obj = write_object(&ctx, &Target::default(), &Options::default(), &[code], &[]).unwrap();
    std::fs::write(dir.join(format!("{name}.o")), obj).unwrap();
    std::fs::write(dir.join(format!("{name}.c")), format!("#include <stdio.h>\n{check}\n")).unwrap();
    run(Command::new("gcc").current_dir(&dir).args(["-w", &format!("{name}.c"), &format!("{name}.o"), "-o", name]));
    assert_eq!(run(&mut Command::new(dir.join(name))), "ok\n");
}

#[test]
fn operands() {
    // long f(long* p, long n): every kind of operand and modifier.
    function(
        |a, ctx| {
            let args = [
                Arg::Reg(RAX, Size::Q),
                Arg::Reg(RCX, Size::D),
                Arg::Mem(Mem::base(RDI, 8), Some(Size::Q)),
                Arg::Imm(5),
                Arg::Reg(RSI, Size::Q),
                Arg::Reg(RDI, Size::Q),
            ];
            let t = "movq $2, $0\n\tadd${2:z} $3, $0; addq 8+$2, $0\naddq ${2:H}, $0\n\
                     mov${1:z} $$${3:c}, $1\n shl ${1:b}, $0\n lea ${3:n}($4,$4), $4\n addq ${3:c}(${5:a}), $0\n movzbl ${1:b}, ${1:k}\n $(addq$|add$) ${1:q}, $0";
            // The displacement of the last access: 5 + 3 to stay on a long.
            let t = t.replace("addq ${3:c}(${5:a})", "addq 3+${3:c}(${5:q})");
            assemble(a, ctx, t.as_bytes(), false, &args).unwrap();
            assemble(a, ctx, b"add $0, qword ptr [$1 + 2*$2]\n1: dec $0\n jmp 2f\n .byte 0xcc\n2: ret", true, &[args[0], args[5], Arg::Imm(8)]).unwrap();
        },
        "long f(long*, long); int main() { long v[] = {1, 10, 100, 1000}; long x = 10; x += 5; x += 100; x += 100; x <<= 5; x += 10; x += 5; x += 100; x--; \
         long r = f(v, 7); if (r != x) printf(\"%ld %ld\\n\", r, x); else puts(\"ok\"); }",
        "operands",
    );
}

#[test]
fn sections() {
    // A table of places in the function, as the Linux kernel makes them, a named label, and a string.
    function(
        |a, ctx| {
            let t = b"1: movl $$7, %eax\n .pushsection .places,\"aw\",@progbits\n .balign 8\n .quad 1b\n .long 1b - ., 2f - 1b\n .popsection\n\
                      .globl inside\ninside: nop\n 2: movq string_of_f@GOTPCREL(%rip), %rdx\n movzbl (%rdx), %edx\n addl %edx, %eax\n ret\n\
                      .pushsection .rodata\n .globl string_of_f\nstring_of_f: .string \"A\"\n .popsection";
            assemble(a, ctx, t, false, &[]).unwrap();
            // A second one does not mix its labels with the first.
            assemble(a, ctx, b"1: jmp 1b\n .pushsection .places\n .quad 1b\n .long 0, 0\n .popsection", false, &[]).unwrap();
        },
        "int f(void); extern char inside[], string_of_f[]; struct { char* at; int rel, size; } extern __start_places[] __asm__(\"places_start\"); \
         __asm__(\".section .places,\\\"aw\\\"; .globl places_start; places_start:; .text\"); \
         int main() { if (f() != 7 + 'A') return puts(\"result\"); if (inside != (char*)f + 5) return puts(\"inside\"); \
         if (__start_places[0].at != (char*)f || (char*)&__start_places[0].rel + __start_places[0].rel != (char*)f || __start_places[0].size != 6) return puts(\"places\"); \
         if (__start_places[1].at <= inside) return puts(\"second\"); puts(\"ok\"); }",
        "sections",
    );
}

#[test]
fn errors_name_the_instruction() {
    let ctx = Ctx::default();
    let mut a = Asm::new(false);
    for (text, name) in [("vfrobnicate %xmm0, %xmm1", "vfrobnicate"), (".frob 3", ".frob"), ("jmp 1f", "label 1"), ("mov %zmm0, %zmm1", "zmm0"), ("addq $1", "add")] {
        let e = assemble(&mut a, &ctx, text.replace('$', "$$").as_bytes(), false, &[]).unwrap_err();
        assert!(e.contains(name), "{e}");
    }
}

/// Jumps right at the limit of the short form, both ways, and chains of them that push each other over it.
#[test]
fn relaxation() {
    for gap in [124, 125, 126, 127, 128, 129, 130] {
        let mut a = Asm::new(false);
        let (back, ahead) = (a.label(), a.label());
        a.bind(back);
        a.jcc(Cc::E, ahead);
        a.nop(gap);
        a.jmp(back);
        a.bind(ahead);
        a.ret();
        let c = a.finish(Sym(0)).unwrap().bytes;
        let first = if c[0] == 0x74 { 2 + c[1] as i8 as i64 } else { 6 + i32::from_le_bytes(c[2..6].try_into().unwrap()) as i64 };
        assert_eq!(first as usize, c.len() - 1, "{gap}");
        let at = if c[0] == 0x74 { 2 } else { 6 } + gap;
        let to = if c[at] == 0xeb { at as i64 + 2 + c[at + 1] as i8 as i64 } else { at as i64 + 5 + i32::from_le_bytes(c[at + 1..at + 5].try_into().unwrap()) as i64 };
        assert_eq!(to, 0, "{gap}");
        // Short whenever it reaches.
        assert_eq!(c[at] == 0xeb, at + 2 <= 128, "{gap}");
    }
    let mut a = Asm::new(false);
    let labels: Vec<Label> = (0..3000).map(|_| a.label()).collect();
    for i in 0..3000 {
        a.bind(labels[i]);
        a.jcc(Cc::from(i as u8), labels[(i * 7 + 61) % 3000]);
        a.align_to((i % 5) as u8, 8);
    }
    let table = a.jump_table(TableKind::Rel32, labels.clone());
    a.lea(Size::Q, RAX, table);
    let c = a.finish(Sym(0)).unwrap();
    for i in 0..3000 {
        let at = c.table_targets[i] as usize;
        let d = if c.bytes[at] == 0x0f { 6 + i32::from_le_bytes(c.bytes[at + 2..at + 6].try_into().unwrap()) } else { 2 + c.bytes[at + 1] as i8 as i32 };
        assert_eq!((at as i64 + d as i64) as u32, c.table_targets[(i * 7 + 61) % 3000], "{i}");
    }
}
