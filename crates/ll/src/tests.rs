use super::*;

const NAMES: &str = "define i32 @f(i32 %0, ptr %1) {
  br label %3
3:
  %4 = phi i32 [ 0, %2 ], [ %x, %3 ]
  %x = add i32 %4, %0
  %5 = icmp slt i32 %x, 10
  br i1 %5, label %3, label %6
6:
  %7 = load i32, ptr %1
  switch i32 %7, label %8 [ i32 -1, label %\"3a\"
    i32 5, label %\"3a\" ]
\"3a\":
  ret i32 1
8:
  call i32 @f(i32 0, ptr null)
  ret i32 %9
}";

const GEPS: &str = "%s = type { i32, [4 x %t] }
%t = type { i16, i64 }
@g = global [3 x %s] zeroinitializer
define ptr @f(ptr %p, i32 %i, i64 %j) {
  %a = getelementptr inbounds nuw [3 x %s], ptr %p, i64 %j, i32 1, i32 1, i64 3, i32 1
  %b = getelementptr %t, ptr %a, i32 %i
  %z = getelementptr %t, ptr %b, i32 0, i32 0
  store ptr getelementptr inbounds (%s, ptr @g, i64 1, i32 1, i64 0, i32 1), ptr %z
  ret ptr %z
}";

const DATA: &str = r#"@a = private unnamed_addr constant [4 x i8] c"hi\0A\00", align 1
@"b c" = internal global { i8, ptr, <2 x float>, x86_fp80 } { i8 7, ptr @a, <2 x float> <float 1.0, float -2.0>, x86_fp80 1.0 }
@rel = hidden constant [2 x i32] [i32 trunc (i64 sub (i64 ptrtoint (ptr @a to i64), i64 ptrtoint (ptr @rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr getelementptr (i8, ptr @a, i64 2) to i64), i64 ptrtoint (ptr getelementptr inbounds ([2 x i32], ptr @rel, i32 0, i32 1) to i64)) to i32)]
@t = external thread_local(initialexec) global i32
@w = extern_weak global i64, align 8
@c = common global [100 x i8] zeroinitializer, align 16
@al = weak alias i32, getelementptr inbounds (i8, ptr @"b c", i64 8)
@if = ifunc i32 (i32), ptr @res
@llvm.used = appending global [1 x ptr] [ptr @a], section "llvm.metadata"
@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 101, ptr @ctor, ptr null }]
@0 = private constant i256 -1
define internal void @ctor() section ".text.x" align 32 {
  ret void
}
define ptr @res() {
  ret ptr null
}"#;

const MEMORY: &str = "define void @f(ptr %p, i64 %n, { i32, ptr } %s) {
  %a = alloca [4 x i32], align 16
  %d = alloca i32, i64 %n
  %x = load volatile i16, ptr %p, align 1
  %y = load atomic i32, ptr %p acquire, align 4
  store atomic i32 %y, ptr %p syncscope(\"singlethread\") release, align 4
  %o = atomicrmw umax ptr %p, i32 %y monotonic, align 4
  %c = cmpxchg weak ptr %p, i32 %y, i32 3 acq_rel monotonic, align 4
  fence seq_cst
  store { i32, ptr } %s, ptr %a, align 16
  store [9 x i64] zeroinitializer, ptr %p, align 8
  %l = load { i32, i64 }, ptr %a, align 8
  call void @llvm.memcpy.p0.p0.i32(ptr align 4 %a, ptr %p, i32 12, i1 true)
  call void @llvm.memset.p0.i64(ptr %p, i8 1, i64 0, i1 false)
  call void @llvm.lifetime.end.p0(ptr %a)
  ret void
}";

const CALLS: &str = r#"@ti = external constant ptr
declare i32 @__gxx_personality_v0(...)
declare noalias ptr @malloc(i64) #0
declare i32 @printf(ptr captures(none), ...)
define void @f(ptr byval(%b) align 8 %x, ptr sret({ i64, i64 }) %r) #1 personality ptr @__gxx_personality_v0 !prof !0 {
entry:
  %m = invoke ptr @malloc(i64 noundef 8) #2
          to label %ok unwind label %lp
ok:
  %n = tail call i32 (ptr, ...) @printf(ptr %m, i32 signext 3) nounwind
  br i1 undef, label %out, label %out, !prof !1
out:
  ret void
lp:
  %e = landingpad { ptr, i32 }
          cleanup
          catch ptr @ti
          filter [1 x ptr] [ptr @ti]
  resume { ptr, i32 } %e
}
%b = type { [3 x i64] }
attributes #0 = { nounwind allockind("alloc,uninitialized") memory(inaccessiblemem: readwrite) "alloc-family"="malloc" }
attributes #1 = { noinline uwtable(sync) "target-cpu"="x86-64-v2" "probe-stack"="inline-asm" }
attributes #2 = { willreturn }
!0 = !{!"function_entry_count", i64 77}
!1 = !{!"branch_weights", !"expected", i32 3, i32 1}
"#;

const METADATA: &str = r#"define i32 @f(ptr %p) {
  %a = load i32, ptr %p, align 4, !tbaa !0, !alias.scope !5, !range !9
  store i32 %a, ptr %p, align 4, !tbaa !10, !noalias !5, !dbg !DILocation(line: 1, scope: !9)
  %b = load i32, ptr %p, align 4, !tbaa !0, !alias.scope !5
  %c = load i32, ptr %p, align 4, !invariant.load !9
    #dbg_value(i32 %a, !9, !DIExpression(), !9)
  ret i32 %b
}
!0 = !{!1, !2, i64 4}
!1 = !{!"S", !2, i64 0, !2, i64 4, !3, i64 8}
!2 = !{!"int", !3, i64 0}
!3 = !{!"omnipotent char", !4, i64 0}
!4 = !{!"root"}
!5 = !{!6, !7}
!6 = distinct !{!6, !8}
!7 = distinct !{!7, !8, !"named"}
!8 = distinct !{!8}
!9 = !{}
!10 = !{!11, !11, i64 0, i64 8}
!11 = !{!12, i64 8, !"long"}
!12 = !{!4, i64 1, !"char"}
"#;

const BLOCKS: &str = "@table = internal constant [2 x ptr] [ptr blockaddress(@f, %a), ptr blockaddress(@f, %b)]
@g = global i8 0
define i64 @f(ptr %p, i1 %c) {
  br i1 %c, label %a, label %x
x:
  indirectbr ptr %p, [label %a, label %b]
a:
  %v = phi i64 [ ptrtoint (ptr @g to i64), %0 ], [ sub (i64 0, i64 ptrtoint (ptr @g to i64)), %x ]
  ret i64 %v
b:
  ret i64 0
}";

const VANISH: &str = "define ptr @f(ptr %p, i1 %c) {
  br label %l
l:
  %q = phi ptr [ %p, %0 ], [ %z, %m ]
  br label %m
m:
  %z = getelementptr i8, ptr %q, i64 0
  %e = call i1 @llvm.expect.i1(i1 %c, i1 false)
  br i1 %e, label %l, label %o
o:
  ret ptr %z
}";

const VECTORS: &str = r#"define <4 x i32> @f(<4 x i32> %a, float %x, ptr %p, <2 x ptr> %q, ...) {
  %s = shufflevector <4 x i32> %a, <4 x i32> poison, <2 x i32> <i32 3, i32 undef>
  %i = insertelement <4 x i32> splat (i32 7), i32 1, i8 2
  %c = icmp samesign ult <4 x i32> %a, <i32 1, i32 2, i32 3, i32 4>
  %r = select reassoc nsz <4 x i1> %c, <4 x i32> %a, <4 x i32> %i
  %f = fcmp fast one float %x, +qnan
  %n = trunc nuw nsw i32 300 to i9
  %w = sext i9 %n to i200
  %v = va_arg ptr %p, i32
  %g = getelementptr [2 x i32], <2 x ptr> %q, i64 1, <2 x i32> <i32 0, i32 1>
  %t = call i32 asm sideeffect "bswap $0", "=r,0,*m,~{dirflag}"(i32 %v, ptr elementtype(i32) %p) #0, !srcloc !0
  %u = ptrtoint ptr %p to i32
  %k = call ptr @llvm.load.relative.i64(ptr %p, i64 4)
  ret <4 x i32> %r
}
declare i64 @llvm.unknown.thing()
attributes #0 = { nounwind memory(none) }
!0 = !{i64 1}"#;

/// Reads, verifies, prints.
fn show(text: &str) -> String {
    let m = read(text.as_bytes()).unwrap_or_else(|e| panic!("{e}\n{text}"));
    let out = print(&m);
    verify(&m).unwrap_or_else(|e| panic!("{e}\n{out}"));
    out
}
/// The body of the first function, one instruction per line, without indentation.
fn body(text: &str) -> Vec<String> {
    let out = show(text);
    let at = out.find("b0:\n").unwrap();
    out[at..].lines().take_while(|l| *l != "}").map(|l| l.trim().to_string()).collect()
}
#[track_caller]
fn has(text: &str, parts: &[&str]) {
    let out = show(text);
    for p in parts {
        assert!(out.contains(p), "no '{p}' in\n{out}");
    }
}
#[track_caller]
fn fails(text: &str, with: &str) {
    match read(text.as_bytes()) {
        Ok(_) => panic!("accepted"),
        Err(e) => assert!(e.contains(with), "{e}"),
    }
}

#[test]
fn numbered_and_forward_names() {
    // The entry is %2; %8 has no label written; %x is used before its definition; a call result nobody named takes %9.
    let b = body(
        NAMES,
    );
    assert_eq!(b[3], "%v5 = phi i32 [ 0, %b0 ], [ %v4, %b1 ]");
    assert_eq!(b[4], "%v4 = add i32 %v5, %v0");
    assert_eq!((&b[10][..], &b[15][..], b.len()), ("i32 -1, label %b4", "%v15 = call i32 @f(i32 0, ptr null)", 17));
}

#[test]
fn geps_and_constants() {
    has(
        GEPS,
        &[
            // 72 (%s) + 8 (its array) + 3 * 16 + 8
            "getelementptr nuw [216 x i8], ptr %v0, i64 %v2",
            "getelementptr nuw i8, ptr %v5.i, i64 136",
            "sext i32 %v1 to i64",
            "getelementptr [16 x i8], ptr %v5",
            "store ptr getelementptr (i8, ptr @g, i64 88), ptr %v",
            "@g = global [216 x i8] zeroinitializer, align 8",
        ],
    );
}

#[test]
fn initializers() {
    has(
        DATA,
        &[
            "@a = private unnamed_addr constant [4 x i8] c\"hi\\0A\\00\", align 1",
            "@\"b c\" = internal global <{ [8 x i8], ptr, [32 x i8] }> <{ [8 x i8] c\"\\07\\00\\00\\00\\00\\00\\00\\00\", ptr @a, \
             [32 x i8] c\"\\00\\00\\80?\\00\\00\\00\\C0",
            "@rel = dso_local hidden constant <{ i32, i32 }> <{ i32 trunc (i64 sub (i64 ptrtoint (ptr @a to i64), i64 \
             ptrtoint (ptr @rel to i64)) to i32), i32 trunc (i64 sub (i64 ptrtoint (ptr getelementptr (i8, ptr @a, i64 2)",
            "@t = external thread_local(initialexec) global [4 x i8], align 4",
            "@w = extern_weak global [8 x i8], align 8",
            "@al = weak alias i8, ptr getelementptr (i8, ptr @\"b c\", i64 8)",
            "@if = ifunc void (), ptr @res",
            "@__unnamed_0 = private",
            "@llvm.compiler.used = appending global [1 x ptr] [ptr @a]",
            "[{ i32, ptr, ptr } { i32 101, ptr @ctor, ptr null }]",
            "@ctor() section \".text.x\" align 32",
        ],
    );
}

#[test]
fn memory_and_atomics() {
    let b = body(
        MEMORY,
    );
    let want = [
        "%v3 = alloca [4 x i32], align 16",
        "mul i64 %v1, 4",
        "alloca i8, i64 %v5, align 4",
        "load volatile i16, ptr %v0, align 1",
        "load atomic i32, ptr %v0 acquire, align 4",
        "store atomic i32 %v8, ptr %v0 syncscope(\"singlethread\") release, align 4",
        "atomicrmw umax ptr %v0, i32 %v8 monotonic, align 4",
        "cmpxchg weak ptr %v0, i32 %v8, i32 3 acq_rel monotonic, align 4",
        "fence seq_cst",
        "store ptr",
        "call void @llvm.memset.p0.i64(ptr align 8 %v0, i8 0, i64 72, i1 false)",
        "insertvalue { i32, i64 }",
        "call void @llvm.memcpy.p0.p0.i64(ptr align 4 %v3, ptr align 1 %v0, i64 12, i1 true)",
        "call void @llvm.lifetime.end.p0(ptr %v3)",
    ];
    for w in want {
        assert!(b.iter().any(|l| l.contains(w)), "no '{w}' in {b:#?}");
    }
    assert!(!b.iter().any(|l| l.contains("i64 0, i1 false")));
}

#[test]
fn exceptions_and_calls() {
    has(
        CALLS,
        &[
            "define void @f(ptr byval([24 x i8]) align 8 %v0, ptr sret([16 x i8]) dereferenceable(16) %v1) uwtable \
             \"probe-stack\"=\"inline-asm\" noinline \"target-features\"=\"+sse3,+ssse3,+sse4.1,+sse4.2,+popcnt,+cx16\"",
            "invoke noalias ptr @malloc(i64 noundef 8) nounwind willreturn memory(argmem: readwrite, inaccessiblemem: readwrite) \
             to label %b1 unwind label %b2",
            "tail call i32 (ptr, ...) @printf(ptr %v",
            ", i32 signext 3) nounwind\n",
            "landingpad { ptr, i32 } cleanup catch ptr @ti filter [1 x ptr] [ptr @ti]",
            "!{!\"function_entry_count\", i64 77}",
            "!{!\"branch_weights\", i32 49152, i32 16384}",
        ],
    );
}

#[test]
fn metadata_on_accesses() {
    let m = read(METADATA.as_bytes()).unwrap();
    verify(&m).unwrap();
    let (c, f) = (&m.ctx, &m.funcs[0]);
    assert_eq!((f.alias.len(), f.nscopes, c.tbaa_tags.len()), (2, 2, 2));
    assert_eq!((f.alias[0].scopes, f.alias[1].noalias, f.alias[1].scopes), (3, 3, 0));
    let s = &c.tbaa_types[c.tbaa_tags[0].base as usize];
    assert_eq!(s.members.iter().map(|m| m.0).collect::<Vec<_>>(), [0, 4, 8]);
    assert_eq!(c.bytes(c.tbaa_names[c.tbaa_tags[1].access as usize]), b"long");
    // int against long, under the same root: apart.
    assert!(!c.tbaa_may_alias(1, 2));
}

#[test]
fn block_addresses_and_phi_constants() {
    let m = read(BLOCKS.as_bytes()).unwrap();
    verify(&m).unwrap();
    let f = &m.funcs[0];
    assert_eq!(f.addr_taken.len(), 2);
    assert_eq!(m.ctx.relocs[0].addend, f.addr_taken[0].0 as i64);
    // Each predecessor computes its value.
    assert_eq!(f.block_insts(f.entry()).map(|v| f.op(v)).collect::<Vec<_>>(), [Op::PtrToInt, Op::CondBr]);
}

#[test]
fn values_that_vanish() {
    // Used before their definition, and defined as something that already exists.
    let b = body(
        VANISH,
    );
    assert_eq!((&b[3][..], &b[8][..]), ("%v4 = phi ptr [ %v0, %b0 ], [ %v4, %b2 ]", "ret ptr %v4"));
    assert!(b.iter().any(|l| l.starts_with("br i1 %v1, ") && l.contains("!prof")), "{b:#?}");
}

#[test]
fn vectors_and_odd_instructions() {
    has(
        VECTORS,
        &[
            "<2 x i32> <i32 3, i32 poison>",
            "insertelement <4 x i32> <i32 7, i32 7, i32 7, i32 7>, i32 1, i8 2",
            "icmp ult <4 x i32> %v0, <i32 1, i32 2, i32 3, i32 4>",
            "fcmp fast one float %v1, f0x7FC00000",
            "trunc nuw nsw i32 300 to i9",
            "to i200",
            "va_arg ptr %v2, i32",
            "add <2 x i64>",
            "asm sideeffect \"bswap $0\", \"=r,0,*m,~{dirflag}\"(i32 %v",
            "ptr elementtype(i32) %v2) nounwind memory(none)",
            "trunc i64",
            "load i32, ptr",
        ],
    );
}

#[test]
fn wide_switch() {
    let b = body(
        "define i32 @f(i128 %x) {
  switch i128 %x, label %d [ i128 1, label %a
    i128 -2, label %b
    i128 7, label %a ]
a:
  %p = phi i32 [ 4, %0 ], [ 4, %0 ]
  ret i32 %p
b:
  ret i32 2
d:
  ret i32 3
}",
    );
    assert!(b.contains(&"%v6 = phi i32 [ 4, %b0 ], [ 4, %b5 ]".to_string()), "{b:#?}");
    assert_eq!(b.iter().filter(|l| l.contains("icmp eq i128 %v0, ")).count(), 3);
}

#[test]
fn end_of_lines() {
    // The attributes and flags after the last declaration are not its own; neither is what follows a call.
    let out = show(
        "define void @f() {
  call void @g() /* here */
  ret void
}
declare void @g()
!llvm.module.flags = !{!0}
attributes #0 = { noreturn memory(none) }
!0 = !{i32 8, !\"PIC Level\", i32 2}
module asm(target_cpu: \"x86-64\")
    \".globl a\"
    \".globl b\"
",
    );
    assert!(out.contains("declare void @g()\n") && out.contains("call void @g()\n"), "{out}");
    assert!(out.contains("module asm \".globl a\"\nmodule asm \".globl b\"") && out.contains("PIC Level"), "{out}");
}

#[test]
fn errors_name_the_line_and_the_thing() {
    fails("define void @f() {\n  %x = call i32 @llvm.weird.i32()\n  ret void\n}\ndeclare i32 @llvm.weird.i32()\n", "line 2: intrinsic llvm.weird.i32");
    fails("define i32 @f() {\n  ret i32 %x\n}\n", "undefined value %x");
    fails("define i32 @f() {\n  br label %z\n}\n", "undefined block %z");
    fails("define void @f() {\n  call void @h()\n  ret void\n}\n", "line 2: undefined name @h");
    fails("define void @f(<vscale x 4 x i32> %a) {\n  ret void\n}\n", "scalable");
    fails("define void @f(i32 %a) {\n  store i64 %a, ptr null\n  ret void\n}\n", "%a has type i32, not i64");
    fails("define void @f(ptr %a) {\n  callbr void asm \"\", \"\"() to label %b []\nb:\n  ret void\n}\n", "'callbr'");
    fails("define void @f(ptr %a) sanitize_address {\n  ret void\n}\n", "sanitize_address");
    fails("@a = global i32 0\n@a = global i32 1\n", "defined twice");
    fails("define void @f() {\n  ret void\n", "closing brace");
    fails("define void @f() {\n  %a = add i32 1, 2\n}\n", "without a terminator");
    fails("target triple = \"i386\"\ntarget datalayout = \"e-m:e-p:32:32\"\n", "data layout");
    for cut in 0..60 {
        // Never a panic, whatever is missing.
        let t = "@a = global [2 x i8] c\"ab\"\ndefine i32 @f() { ret i32 0 }\n";
        _ = read(&t.as_bytes()[..cut.min(t.len())]);
    }
}

/// Damaged text gives an error, or a module the verifier can look at: never a panic.
#[test]
fn damaged_text() {
    let texts = [NAMES, GEPS, DATA, MEMORY, CALLS, METADATA, BLOCKS, VANISH, VECTORS];
    let mut seed = 1u64;
    let mut rnd = |n: usize| {
        seed ^= seed << 13;
        seed ^= seed >> 7;
        seed ^= seed << 17;
        seed as usize % n.max(1)
    };
    let mut accepted = 0;
    // One example of each place that panics.
    let mut bad: Vec<(String, String)> = Vec::new();
    // ZEUS_FUZZ=1000000 to look longer.
    let rounds = std::env::var("ZEUS_FUZZ").ok().and_then(|n| n.parse().ok()).unwrap_or(12_000);
    for round in 0..rounds {
        let mut t = texts[round % texts.len()].as_bytes().to_vec();
        for _ in 0..=rnd(3) {
            let (at, other) = (rnd(t.len()), rnd(t.len()));
            match rnd(9) {
                0 => _ = t.remove(at),
                1 => t[at] = b"0%@!(){}[]<>,=\"*;:-x9 \n"[rnd(23)],
                2 => t[at] = t[other],
                // A piece moved over another one.
                3 => {
                    let n = rnd(24).min(t.len() - at.max(other));
                    t.copy_within(at..at + n, other);
                }
                4 => t.truncate(at.max(20)),
                // A word in place of another: often still readable, and wrong.
                _ => {
                    let cut = |c: &u8| b" ,()[]{}<>\n".contains(c);
                    let word = |i: usize| {
                        let a = t[..i].iter().rposition(cut).map_or(0, |a| a + 1);
                        a..t[i..].iter().position(cut).map_or(t.len(), |b| i + b).max(a)
                    };
                    let w = t[word(other)].to_vec();
                    t.splice(word(at), w);
                }
            }
        }
        let run = std::panic::catch_unwind(|| read(&t).map(|m| verify(&m).map(|()| print(&m).len())));
        match run {
            Ok(r) => accepted += matches!(r, Ok(Ok(_))) as u32,
            Err(e) => {
                let what = e.downcast_ref::<String>().cloned().or(e.downcast_ref::<&str>().map(|s| s.to_string()));
                let what = what.unwrap_or_default().replace(|c: char| c.is_ascii_digit(), "");
                if !bad.iter().any(|b| b.0 == what) {
                    bad.push((what, String::from_utf8_lossy(&t).into_owned()));
                }
            }
        }
    }
    assert!(bad.is_empty(), "{}", bad.iter().map(|b| format!("\n==== {}\n{}", b.0, b.1)).collect::<String>());
    assert!(accepted > 500, "{accepted}");
}
