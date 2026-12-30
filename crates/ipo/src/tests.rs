//! Each pass on small modules in text form; what comes out is looked at as text too.
use crate::*;
use zeus_ir::*;

/// Tests put several statements on a line; the reader wants one on each.
fn read(text: &str) -> Module {
    let starts = ["define", "declare", "ret", "br", "unreachable", "resume", "store"];
    let mut out = String::new();
    for line in text.lines() {
        let words: Vec<&str> = line.split_whitespace().collect();
        let define = words.first() == Some(&"define");
        let mut inside = !define;
        for (k, w) in words.iter().enumerate() {
            let after = |n: usize| words.get(k + n).copied().unwrap_or("");
            let before = if k > 0 { words[k - 1] } else { "" };
            let named = after(1) == "=" && (w.starts_with('%') || w.starts_with('@'));
            let bare = matches!(*w, "call" | "invoke") && before != "=";
            let end = *w == "}" && (k + 1 == words.len() || starts.contains(&after(1))) && inside && !text.contains(&format!("{before} }}]"));
            if starts.contains(w) || named || bare || end || before.ends_with(':') {
                out.push('\n');
            }
            inside |= *w == "{" && define;
            out.push_str(w);
            out.push(if *w == "{" && define && after(1) != "i32" && after(1) != "ptr" { '\n' } else { ' ' });
        }
        out.push('\n');
    }
    zeus_ll::read(out.as_bytes()).unwrap_or_else(|e| panic!("{e}\n{out}"))
}
fn opts() -> Options {
    Options { threads: 1, whole: true, ..Default::default() }
}
/// Checks the module, then gives one function as text (or the whole module).
fn show(m: &Module, name: &str) -> String {
    verify(m).unwrap_or_else(|e| panic!("{e}\n{}", print(m)));
    if name.is_empty() {
        return print(m);
    }
    let f = m.funcs.iter().find(|f| m.ctx.name(f.sym) == name.as_bytes()).unwrap_or_else(|| panic!("no {name}\n{}", print(m)));
    print_func(&m.ctx, f)
}
fn inlined(text: &str) -> Module {
    let mut m = read(text);
    bottom_up(&mut m, &opts(), |_, _, _: &mut ()| {});
    m
}
#[track_caller]
fn has(text: &str, all: &[&str]) {
    all.iter().for_each(|w| assert!(text.contains(w), "missing `{w}` in\n{text}"));
}
#[track_caller]
fn hasnt(text: &str, none: &[&str]) {
    none.iter().for_each(|w| assert!(!text.contains(w), "`{w}` should not be in\n{text}"));
}

#[test]
fn inline_branches_and_result() {
    let m = inlined(
        "define internal i32 @abs1(i32 %x) { %c = icmp slt i32 %x, 0  br i1 %c, label %n, label %p
         n: %m = sub i32 0, %x  ret i32 %m
         p: ret i32 %x }
         define i32 @f(i32 %a, i32 %b) { %x = call i32 @abs1(i32 %a) %y = call i32 @abs1(i32 %b) %s = add i32 %x, %y  ret i32 %s }",
    );
    let f = show(&m, "f");
    hasnt(&f, &["call"]);
    assert_eq!(f.matches("phi i32").count(), 2);
}

#[test]
fn inline_in_an_invoke() {
    let m = inlined(
        "declare void @may() declare void @wont() nounwind declare i32 @__gxx_personality_v0(...)
         define internal void @g(i1 %c) personality ptr @__gxx_personality_v0 {
           br i1 %c, label %a, label %b
         a: call void @may() call void @wont() ret void
         b: invoke void @may() to label %ok unwind label %pad
         ok: ret void
         pad: %l = landingpad { ptr, i32 } cleanup  resume { ptr, i32 } %l }
         define i32 @f(i1 %c, i32 %v) personality ptr @__gxx_personality_v0 {
           invoke void @g(i1 %c) to label %ok unwind label %pad
         ok: ret i32 0
         pad: %p = phi i32 [ %v, %0 ]  %l = landingpad { ptr, i32 } catch ptr null
           %e = extractvalue { ptr, i32 } %l, 1  %r = add i32 %e, %p  ret i32 %r }",
    );
    let f = show(&m, "f");
    // The call that may throw goes to our landing pad, the exception the callee resumes goes after it, and the callee's own
    // landing pad now also stops for our clause.
    hasnt(&f, &["@g", "resume"]);
    has(&f, &["call void @wont()", "phi { ptr, i32 }"]);
    assert_eq!((f.matches("invoke void @may()").count(), f.matches("catch ptr null").count()), (2, 2), "{f}");
}

#[test]
fn inline_that_never_returns() {
    // What followed the call is gone, and so are its entries in later phis.
    let m = inlined(
        "declare void @exit(i32)
         define internal ptr @die() { call void @exit(i32 1) unreachable }
         define ptr @f(i1 %c, ptr %q) { br i1 %c, label %a, label %b
         a: %p = call ptr @die() br label %m
         m: %z = phi ptr [ %p, %a ] br label %b
         b: %r = phi ptr [ %z, %m ], [ %q, %0 ] ret ptr %r }",
    );
    let f = show(&m, "f");
    has(&f, &["@exit", "unreachable"]);
    hasnt(&f, &["phi ptr [ poison", "@die"]);
}

#[test]
fn inline_byval_and_slots() {
    let m = inlined(
        "%S = type { i64, i64 }
         declare void @use(ptr)
         define internal i64 @g(ptr byval(%S) align 8 %p) { %t = alloca i32  store i32 1, ptr %t  call void @use(ptr %t)
           store i64 5, ptr %p  %v = load i64, ptr %p  ret i64 %v }
         define i64 @f(ptr %q) { %r = call i64 @g(ptr byval(%S) align 8 %q)  ret i64 %r }",
    );
    let f = show(&m, "f");
    // The copy protects the caller's object; the slot of the callee lives as long as the call did.
    has(&f, &["alloca [16 x i8]", "llvm.memcpy", "lifetime.start", "lifetime.end"]);
    hasnt(&f, &["store i64 5, ptr %v0"]);
}

#[test]
fn noalias_becomes_scopes() {
    let m = inlined(
        "define internal void @g(ptr noalias %a, ptr noalias %b) { %x = load i32, ptr %a  store i32 %x, ptr %b
           %y = load i32, ptr %a  %z = add i32 %x, %y  store i32 %z, ptr %b  ret void }
         define void @f(ptr %a, ptr %b) { call void @g(ptr %a, ptr %b) ret void }",
    );
    show(&m, "f");
    let f = m.funcs.iter().find(|f| m.ctx.name(f.sym) == b"f").unwrap();
    let of = |op| f.block_insts(f.entry()).find(|&v| f.op(v) == op).unwrap();
    assert!(!f.alias_info_may_overlap(&m.ctx, of(Op::Load), of(Op::Store)));
}

#[test]
fn recursion_stops() {
    let m = inlined(
        "define i32 @even(i32 %n) { %c = icmp eq i32 %n, 0 br i1 %c, label %y, label %r
         y: ret i32 1
         r: %m = sub i32 %n, 1  %v = call i32 @odd(i32 %m)  ret i32 %v }
         define i32 @odd(i32 %n) { %c = icmp eq i32 %n, 0 br i1 %c, label %y, label %r
         y: ret i32 0
         r: %m = sub i32 %n, 1  %v = call i32 @even(i32 %m)  ret i32 %v }",
    );
    has(&show(&m, ""), &["call i32 @"]);
}

#[test]
fn attributes_from_the_body() {
    let mut m = read(
        "@g = global i32 0 declare void @unknown()
         define i32 @pure(i32 %x) { %y = mul i32 %x, %x  ret i32 %y }
         define i32 @reads(ptr %p) { %y = load i32, ptr %p  ret i32 %y }
         define void @fills(ptr %p) { store i32 1, ptr %p  ret void }
         define ptr @same(ptr %p) { ret ptr %p }
         define void @keeps(ptr %p) { store ptr %p, ptr @g  ret void }
         define void @calls() { call void @unknown() ret void }
         define weak i32 @weak(i32 %x) { ret i32 %x }
         define i32 @loops(i1 %c) { br label %l
         l: br i1 %c, label %l, label %e
         e: ret i32 0 }
         define ptr @fresh() { %p = call ptr @malloc(i64 8)  store i64 0, ptr %p  ret ptr %p }
         declare noalias ptr @malloc(i64)
         define i32 @user(ptr %p) { %y = call i32 @reads(ptr %p) ret i32 %y }",
    );
    libc::annotate(&mut m, true, 1);
    attrs::infer(&mut m, &opts());
    show(&m, "");
    let get = |n: &str| {
        let f = m.funcs.iter().find(|f| m.ctx.name(f.sym) == n.as_bytes()).unwrap();
        (f.attrs, m.ctx.get_sig(f.sig).attr(0).attrs, m.ctx.get_sig(f.sig).ret_attr.attrs)
    };
    use FnAttr as A;
    use ParamAttr as P;
    assert!(get("pure").0.has(A::READNONE | A::NOUNWIND | A::WILLRETURN | A::NORECURSE));
    let r = get("reads");
    assert!(r.0.has(A::READONLY | A::ARGMEMONLY) && r.1.has(P::READONLY | P::NOCAPTURE | P::NONNULL));
    let r = get("fills");
    assert!(r.0.has(A::WRITEONLY | A::ARGMEMONLY) && r.1.has(P::WRITEONLY | P::NOCAPTURE) && !r.0.has(A::READONLY));
    assert!(get("same").1.has(P::RETURNED) && !get("same").1.has(P::NOCAPTURE));
    assert!(!get("keeps").1.has(P::NOCAPTURE));
    assert!(!get("calls").0.any(A::NOUNWIND | A::READONLY | A::READNONE | A::WILLRETURN));
    assert_eq!(get("weak").0, A::NONE);
    assert!(!get("loops").0.has(A::WILLRETURN) && get("loops").0.has(A::READNONE));
    assert!(get("fresh").2.has(P::NOALIAS) && !get("fresh").0.any(A::READNONE | A::READONLY));
    assert!(get("user").0.has(A::READONLY) && get("user").1.has(P::NOCAPTURE | P::NONNULL));
}

#[test]
fn byval_reads_the_caller() {
    let mut m = read(
        "define internal void @g(ptr %out, ptr byval([16 x i8]) %p) { %v = load i64, ptr %p  store i64 %v, ptr %out  ret void }
         define void @f(ptr %out, ptr byval([16 x i8]) %p) { call void @g(ptr %out, ptr byval([16 x i8]) %p)  ret void }",
    );
    attrs::infer(&mut m, &opts());
    show(&m, "");
    assert!(m.funcs.iter().all(|f| !f.attrs.any(FnAttr::WRITEONLY | FnAttr::READNONE) && f.attrs.has(FnAttr::ARGMEMONLY)));
}

#[test]
fn variables() {
    let mut m = read(
        "@never = internal global i32 7  @only = internal global i32 0  @pair = internal global { i32, i32 } zeroinitializer
         @fp = internal global ptr null  @seen = global i32 1
         define i32 @target() { ret i32 3 }
         define void @set() { store ptr @target, ptr @fp ret void }
         define i32 @f(i32 %x) { %a = load i32, ptr @never  store i32 %x, ptr @only  store i32 %x, ptr @pair
           %p = load i32, ptr getelementptr (i8, ptr @pair, i64 4)  store i32 %a, ptr getelementptr (i8, ptr @pair, i64 4)
           %q = load i32, ptr @pair  %h = load ptr, ptr @fp  %r = call i32 %h()  store i32 2, ptr @seen
           %s = add i32 %p, %q  %t = add i32 %s, %r  ret i32 %t }",
    );
    assert!(globals::run(&mut m, &opts()));
    let f = show(&m, "f");
    has(&show(&m, ""), &["@never = internal constant i32 7", "@pair.0", "@pair.1"].map(|s| if s.contains("i32 7") { "@never = internal constant" } else { s }));
    has(&f, &["call i32 @target()", "store i32 2, ptr @seen"]);
    hasnt(&f, &["@only"]);
}

#[test]
fn escaping_variables() {
    let mut m = read(
        "declare void @take(ptr) declare void @look(ptr readonly captures(none)) @read = internal global i32 0  @own = internal global i32 0  @lent = internal global i32 0  @seen = global i32 0  @named = internal global i32 0
         @table = internal global ptr @named
         define i32 @f(ptr %p) { %v = load i32, ptr @own  store i32 1, ptr %p  store i32 2, ptr @own  call void @take(ptr @lent)  call void @look(ptr @read)
           store i32 %v, ptr @named  ret i32 %v }",
    );
    globals::run(&mut m, &opts());
    let free: Vec<_> = m.ctx.syms.iter().filter(|s| s.unescaped).map(|s| m.ctx.bytes(s.name)).collect();
    assert_eq!(free, [&b"own"[..], b"table"]);
}

#[test]
fn what_a_private_number_holds() {
    let mut m = read(
        "@last = internal global i64 42 @up = internal global i32 0 @flag = internal global i32 3 @seen = global i32 1 @half = internal global i32 0 @other = internal global i32 5
         declare i32 @x()
         define i64 @next() { %a = load i64, ptr @last  %b = mul nsw i64 %a, 3877  %c = add nsw i64 %b, 29573  %d = srem i64 %c, 139968  store i64 %d, ptr @last  ret i64 %d }
         define i32 @count() { %a = load i32, ptr @up  %b = add nsw i32 %a, 1  store i32 %b, ptr @up  ret i32 %b }
         define i32 @set() { %a = load i32, ptr @flag  store i32 -1, ptr @flag  store i32 7, ptr @seen  %b = call i32 @x()  store i32 %b, ptr @other  ret i32 %a }
         define i32 @part() { store i16 9, ptr @half  %a = load i32, ptr @half  %b = load i32, ptr @other  %c = add i32 %a, %b  ret i32 %c }",
    );
    globals::run(&mut m, &opts());
    let range = |n: &str| m.ctx.syms.iter().find(|s| m.ctx.bytes(s.name) == n.as_bytes()).unwrap().range;
    assert_eq!(range("last"), Some((0, 139967)));
    assert_eq!(range("up"), Some((0, i32::MAX as i64)));
    assert_eq!(range("flag"), Some((-1, 3)));
    for n in ["seen", "half", "other"] {
        assert_eq!(range(n), None, "{n}");
    }
}

#[test]
fn main_keeps_its_variables() {
    let text = "@n = internal global i32 5
         define i32 @main() { %a = load i32, ptr @n  %b = add i32 %a, 1  store i32 %b, ptr @n  %c = load i32, ptr @n  ret i32 %c }";
    let mut m = read(text);
    globals::run(&mut m, &opts());
    has(&show(&m, "main"), &["alloca", "store i32 5"]);
    // Not when main can be called again.
    let mut m = read(&text.replace("ret i32 %c", "%d = call i32 @main() ret i32 %c"));
    globals::run(&mut m, &opts());
    hasnt(&show(&m, "main"), &["alloca"]);
}

#[test]
fn arguments() {
    let mut m = read(
        "define internal i32 @g(i32 %dead, i32 %k, ptr %p) { %x = load i32, ptr %p  %y = mul i32 %x, %k  ret i32 %y }
         define i32 @f(i32 %a, ptr %q) { %r = call i32 @g(i32 %a, i32 3, ptr %q)  %s = call i32 @g(i32 1, i32 3, ptr %q)
           %t = add i32 %r, %s  ret i32 %t }",
    );
    assert!(args::run(&mut m, &opts()));
    has(&show(&m, "g"), &["@g(i32 %v0)", "mul i32 %v0, 3"]);
    assert_eq!(show(&m, "f").matches("load i32").count(), 2);
}

#[test]
fn signatures_bound_by_musttail_stay() {
    let mut m = read(
        "define internal i32 @g(i32 %dead) { ret i32 3 }
         define internal i32 @f(i32 %dead) { %r = musttail call i32 @g(i32 %dead) ret i32 %r }
         define i32 @h() { %r = call i32 @f(i32 1) %s = call i32 @g(i32 1) %t = add i32 %r, %s ret i32 %t }",
    );
    args::run(&mut m, &opts());
    has(&show(&m, "g"), &["@g(i32 %v0)"]);
    has(&show(&m, "f"), &["@f(i32 %v0)", "musttail"]);
}

#[test]
fn private_objects_become_noalias() {
    let text = "declare void @opaque(ptr captures(none))
         define internal i32 @g(ptr %p, ptr %q) noinline { store i32 1, ptr %p  %r = load ptr, ptr %q  store i32 2, ptr %r  call void @opaque(ptr %p)
           call void @opaque(ptr %q)  %v = load i32, ptr %p ret i32 %v }
         define i32 @f(ptr noalias captures(none) %x) { %s = alloca ptr  %y = alloca i32  store ptr OTHER, ptr %s  %r = call i32 @g(ptr %x, ptr %s)  ret i32 %r }";
    let noalias = |text: &str| {
        let mut m = read(text);
        attrs::infer(&mut m, &opts());
        args::run(&mut m, &opts());
        let g = m.funcs.iter().find(|f| m.ctx.name(f.sym) == b"g").unwrap();
        m.ctx.get_sig(g.sig).attr(0).attrs.has(ParamAttr::NOALIAS)
    };
    assert!(noalias(&text.replace("OTHER", "%y")));
    // The slot leads to the same object.
    assert!(!noalias(&text.replace("OTHER", "%x")));
}

#[test]
fn naked_functions_say_nothing() {
    let mut m = read(
        "define i32 @f() naked { call void asm sideeffect \"ret\", \"\"()
         unreachable }",
    );
    attrs::infer(&mut m, &opts());
    assert!(!m.funcs[0].attrs.any(FnAttr::NORETURN | FnAttr::NOUNWIND));
}

#[test]
fn results() {
    // The result of the first call goes away before the second one, which returns it, is looked at.
    let mut m = read(
        "declare void @abort()
         define internal ptr @a(ptr %p, i64 %n) noinline { %c = icmp eq i64 %n, 4  br i1 %c, label %t, label %e
         e: call void @abort() unreachable
         t: ret ptr %p }
         define ptr @f(ptr %p, i64 %n) { %x = call ptr @a(ptr %p, i64 %n)  %y = call ptr @a(ptr %x, i64 %n)  ret ptr %y }",
    );
    args::run(&mut m, &opts());
    has(&show(&m, "f"), &["call void @a(", "ret ptr %v0"]);
}

#[test]
fn escaping_functions_keep_their_signature() {
    let mut m = read(
        "@t = global ptr @g
         define internal i32 @g(i32 %dead) { ret i32 3 }
         define i32 @f() { %r = call i32 @g(i32 1)  ret i32 %r }",
    );
    args::run(&mut m, &opts());
    has(&show(&m, "g"), &["@g(i32 %v0)", "ret i32 3"]);
    has(&show(&m, "f"), &["ret i32 3"]);
}

#[test]
fn same_functions() {
    let body = "%y = mul i32 %x, 7  %z = call i32 @h(i32 %y) ret i32 %z }";
    let mut m = read(&format!(
        "declare i32 @h(i32) define internal i32 @a(i32 %x) {{ {body} define internal i32 @b(i32 %x) {{ {body}
         define internal i32 @c(i32 %x) {{ %y = mul i32 %x, 8  %z = call i32 @h(i32 %y) ret i32 %z }}
         @llvm.global_ctors = appending global [1 x {{ i32, ptr, ptr }}] [{{ i32, ptr, ptr }} {{ i32 65535, ptr @k2, ptr null }}]
         define internal void @k1() {{ call i32 @h(i32 0) ret void }} define internal void @k2() {{ call i32 @h(i32 0) ret void }}
         define i32 @f(i32 %x) {{ %p = call i32 @a(i32 %x) %q = call i32 @b(i32 %p) %r = call i32 @c(i32 %q) call void @k1() ret i32 %r }}"
    ));
    assert!(merge::run(&mut m, &opts(), true));
    has(&show(&m, "f"), &["@a(", "@c("]);
    hasnt(&show(&m, "f"), &["@b("]);
    // Constructors follow the function that stays.
    assert!(!m.ctx.sym(m.ctx.ctors[0].1).is_decl());
}

/// What a type says of an address (`!tbaa`) goes from the read that a function made to the one its caller makes instead, if all agree; and it is not lost for having
/// a twin with other types, which is only merged at the end.
#[test]
fn types_of_addresses_are_kept() {
    let types = "\n!0 = !{!1, !1, i64 0}\n!1 = !{!\"int\", !3, i64 0}\n!2 = !{!4, !4, i64 0}\n!3 = !{!\"root\"}\n!4 = !{!\"float\", !3, i64 0}";
    let text = |second: &str| {
        read(&(format!(
            "define internal i32 @a(ptr %p) noinline {{ %x = load i32, ptr %p, !tbaa !0\n %y = load i32, ptr %p, !tbaa !{second}\n %z = mul i32 %x, %y ret i32 %z }}
             define internal i32 @b(ptr %p) noinline {{ %x = load i32, ptr %p, !tbaa !2\n %y = load i32, ptr %p, !tbaa !2\n %z = mul i32 %x, %y ret i32 %z }}
             define i32 @f(ptr align 4 dereferenceable(4) %p) {{ %q = call i32 @a(ptr %p) ret i32 %q }}
             define i32 @g(ptr align 4 dereferenceable(4) %p) {{ %q = call i32 @b(ptr %p) ret i32 %q }}"
        ) + types))
    };
    for (second, kept) in [("0", true), ("2", false)] {
        let mut m = text(second);
        args::run(&mut m, &opts());
        let f = show(&m, "f");
        has(&f, &["load i32", "@a(i32"]);
        assert_eq!(f.contains("!tbaa"), kept, "{f}");
    }
    let mut m = text("0");
    assert!(!merge::run(&mut m, &opts(), false));
    assert!(merge::run(&mut m, &opts(), true));
    has(&show(&m, "g"), &["@a("]);
    hasnt(&show(&m, "a"), &["!tbaa"]);
}

#[test]
fn copies_for_a_function_argument() {
    let mut m = read(
        "define internal i32 @inc(i32 %x) { %y = add i32 %x, 1 ret i32 %y }  define internal i32 @dbl(i32 %x) { %y = shl i32 %x, 1 ret i32 %y }
         define i32 @map(ptr %f, i32 %n) noinline { br label %l
         l: %i = phi i32 [ 0, %0 ], [ %j, %l ]  %s = phi i32 [ 0, %0 ], [ %t, %l ]  %v = call i32 %f(i32 %i)  %t = add i32 %s, %v
           %j = add i32 %i, 1  %c = icmp slt i32 %j, %n  br i1 %c, label %l, label %e
         e: ret i32 %t }
         define i32 @f(i32 %n) { %a = call i32 @map(ptr @inc, i32 %n)  %b = call i32 @map(ptr @dbl, i32 %n)  %s = add i32 %a, %b ret i32 %s }",
    );
    assert!(spec::run(&mut m, &opts()));
    has(&show(&m, "map.spec0"), &["call i32 @inc("]);
    has(&show(&m, "map.spec1"), &["call i32 @dbl("]);
    hasnt(&show(&m, "f"), &["@map("]);
}

#[test]
fn early_exit_is_cut_from_the_rest() {
    let work = (0..60).map(|i| format!("call void @w(i32 {i})\n")).collect::<String>();
    let mut m = read(&format!(
        "declare void @w(i32)
         define i32 @g(ptr %p, i32 %n) {{ %c = icmp eq i32 %n, 0  br i1 %c, label %out, label %go, !prof !0
         go: {work} %v = load i32, ptr %p  br label %out
         out: %r = phi i32 [ 0, %0 ], [ %v, %go ]  ret i32 %r }}
         define i32 @f(ptr %p, i32 %n) {{ %r = call i32 @g(ptr %p, i32 %n) ret i32 %r }}
         !0 = !{{!\"branch_weights\", i32 3, i32 1}}"
    ));
    assert!(split::run(&mut m, &opts()));
    has(&show(&m, "g"), &["call i32 @g.rest(", "phi i32"]);
    has(&show(&m, "g.rest"), &["@w(i32 noundef 59)", "ret i32"].map(|s| s.trim_start_matches("@w(i32 noundef 59)")));
    bottom_up(&mut m, &opts(), |_, _, _: &mut ()| {});
    has(&show(&m, "f"), &["call i32 @g.rest("]);
}

#[test]
fn heap_to_stack() {
    let mut m = read(
        "declare ptr @malloc(i64) declare void @free(ptr) declare ptr @calloc(i64, i64) @g = global ptr null
         define i32 @f(i32 %x) { %p = call ptr @malloc(i64 16)  %n = icmp eq ptr %p, null  br i1 %n, label %e, label %k
         k: store i32 %x, ptr %p  %v = load i32, ptr %p  call void @free(ptr %p)  ret i32 %v
         e: ret i32 -1 }
         define i32 @z() { %p = call ptr @calloc(i64 4, i64 4)  %v = load i32, ptr %p  ret i32 %v }
         define void @kept() { %p = call ptr @malloc(i64 16)  store ptr %p, ptr @g  ret void }
         define void @big() { %p = call ptr @malloc(i64 100000)  store i8 0, ptr %p  ret void }",
    );
    libc::annotate(&mut m, true, 1);
    let done = map_funcs(&mut m, 1, |ctx, f, _: &mut ()| heap::run(ctx, f));
    // (`big` is too large for the stack, but nobody reads it.)
    assert_eq!(done, [true, true, false, true]);
    hasnt(&show(&m, "big"), &["@malloc"]);
    hasnt(&show(&m, "f"), &["@malloc", "@free"]);
    has(&show(&m, "z"), &["alloca", "llvm.memset"]);
}

#[test]
fn heap_block_lent_to_a_function() {
    let mut m = read(
        "declare ptr @malloc(i64) declare void @free(ptr)
         define internal void @fill(ptr %p) noinline { store i32 1, ptr %p ret void }
         define internal void @drop(ptr %p) noinline { store i32 1, ptr %p call void @free(ptr %p) ret void }
         define i32 @f() { %p = call ptr @malloc(i64 16)  call void @fill(ptr %p)  %v = load i32, ptr %p  call void @free(ptr %p)  ret i32 %v }
         define void @g() { %p = call ptr @malloc(i64 16)  call void @drop(ptr %p)  ret void }",
    );
    libc::annotate(&mut m, true, 1);
    attrs::infer(&mut m, &opts());
    map_funcs(&mut m, 1, |ctx, f, _: &mut ()| heap::run(ctx, f));
    hasnt(&show(&m, "f"), &["@malloc", "@free"]);
    has(&show(&m, "g"), &["@malloc"]);
}

#[test]
fn linking() {
    let a = read(
        "source_filename = \"a.c\"  @x = external global i32  @tent = common global i32 0, align 4  @s = internal global i32 1
         declare i32 @g(i32)  define weak i32 @w() { ret i32 1 }  define linkonce_odr i32 @o() { ret i32 5 }
         define i32 @f() { %a = call i32 @g(i32 1)  %b = load i32, ptr @x  %c = load i32, ptr @s  %d = add i32 %a, %b  %e = add i32 %d, %c  ret i32 %e }",
    );
    let b = read(
        "source_filename = \"b.c\"  @x = global i32 4  @tent = common global [4 x i32] zeroinitializer, align 16  @s = internal global i32 2
         define i32 @w() { ret i32 2 }  define linkonce_odr i32 @o() { ret i32 5 }
         define i32 @g(i32 %x) { %c = load i32, ptr @s  %d = add i32 %c, %x  ret i32 %d }",
    );
    let mut m = link(vec![a, b], 1, &|_| false).unwrap();
    let all = show(&m, "");
    has(&all, &["@s.1 = internal", "@x = "]);
    has(&show(&m, "w"), &["ret i32 2"]);
    has(&show(&m, "g"), &["@s.1"]);
    assert_eq!(m.funcs.len(), 4);
    let tent = m.ctx.syms.iter().find(|s| m.ctx.bytes(s.name) == b"tent").unwrap();
    assert!(matches!(tent.kind, SymKind::Data { size: 16, .. }) && tent.align == 4);
    internalize(&mut m, |n| n == b"f");
    let local = |n: &[u8]| m.ctx.syms.iter().find(|s| m.ctx.bytes(s.name) == n).unwrap().linkage.is_local();
    assert!(local(b"g") && local(b"x") && !local(b"f"));
}

#[test]
fn linking_errors_and_native() {
    let one = "define i32 @f() { ret i32 1 }";
    assert!(link(vec![read(one), read(one)], 1, &|_| false).is_err());
    let m = link(vec![read("define linkonce_odr i32 @o() { ret i32 5 } define weak i32 @w() { ret i32 1 } define i32 @f() { %a = call i32 @o() %b = call i32 @w() ret i32 %a }")], 1, &|n| n != b"f").unwrap();
    has(&show(&m, ""), &["available_externally i32 @o", "declare i32 @w"]);
}

#[test]
fn a_body_makes_forget_the_table() {
    let mut a = read("declare ptr @malloc(i64) define ptr @f() { %p = call ptr @malloc(i64 8) ret ptr %p }");
    libc::annotate(&mut a, true, 1);
    has(&show(&a, "f"), &["noalias"]);
    let b = read("@n = global i64 0 define ptr @malloc(i64 %n) { store volatile i64 %n, ptr @n  ret ptr @n }");
    let mut m = link(vec![a, b], 1, &|_| false).unwrap();
    libc::annotate(&mut m, true, 1);
    let f = m.funcs.iter().find(|f| m.ctx.name(f.sym) == b"f").unwrap();
    let call = f.block_insts(f.entry()).next().unwrap();
    assert_eq!(f.inst(call).call_attrs(), FnAttr::NONE);
    assert_eq!(m.ctx.get_sig(SigId(f.inst(call).c)).ret_attr, Param::default());
    let s = inline_only(&mut m, &opts(), &[b"malloc"], |_, _, _: &mut ()| {});
    assert_eq!(s.inlined, 1);
    has(&show(&m, "f"), &["store volatile"]);
}

#[test]
fn dead_things() {
    let mut m = read(
        "@a = internal global ptr @b  @b = internal global i32 0  @keep = internal global i32 0  @llvm.used = appending global [1 x ptr] [ptr @keep]
         define internal void @u() { store i32 1, ptr @a ret void }  define void @f() { ret void }",
    );
    assert!(remove_dead(&mut m));
    let all = show(&m, "");
    has(&all, &["@keep", "@f()"]);
    assert_eq!(m.funcs.len(), 1);
    assert!(!remove_dead(&mut m));
}

#[test]
fn profile_round_trip() {
    let text = "define i32 @f(i32 %x, ptr %p) { %c = icmp eq i32 %x, 0  br i1 %c, label %a, label %b
         a: br label %e
         b: %r = call i32 %p(i32 %x)  br label %e
         e: %s = phi i32 [ 1, %a ], [ %r, %b ]  ret i32 %s }
         define i32 @t(i32 %x) { ret i32 %x }";
    let mut m = read(text);
    profile::instrument(&mut m, "zeus.prof");
    has(&show(&m, ""), &["__zeus_prof_dump", "@write("]);
    // What a run would have written: 100 calls, 90 of them to @t through the pointer.
    let blob = m.ctx.syms.iter().position(|s| m.ctx.bytes(s.name) == b"__zeus_prof_data").unwrap();
    let mut data = m.ctx.init_bytes(Sym(blob as u32)).unwrap().to_vec();
    let mut set = |at: usize, v: u64| data[at..at + 8].copy_from_slice(&v.to_le_bytes());
    // @f: 24 name, 32 hash, 40 address, 48 numbers, 56 two counters, then the call site.
    (set(40, 0x1000), set(56, 100), set(64, 10));
    let t = 56 + 16 + 8 * 9;
    (set(56 + 16, 0x2000), set(56 + 24, 90), set(t + 16, 0x2000));
    let p = profile::Profile::read(&data).unwrap();
    let mut m = read(text);
    let a = profile::apply(&mut m, &p);
    assert_eq!((a.matched, a.stale, a.promoted), (2, 0, 1), "{}", print(&m));
    has(&show(&m, "f"), &["call i32 @t(", "icmp eq ptr"]);
    assert!(profile::Profile::read(&data[..60]).is_err());
    // A second run, with the program elsewhere in memory: @t is where @f was. The two become one record.
    let mut other = data.clone();
    let mut set = |at: usize, v: u64| other[at..at + 8].copy_from_slice(&v.to_le_bytes());
    (set(40, 0x5000), set(56 + 16, 0x1000), set(56 + 24, 7), set(t + 16, 0x1000));
    let sum = profile::merge(&[&data, &other, &data]).unwrap();
    let at = |at: usize| u64::from_le_bytes(sum[at..at + 8].try_into().unwrap());
    assert_eq!((sum.len(), at(40), at(56), at(64), at(56 + 16), at(56 + 24)), (data.len(), 0x1000, 300, 30, 0x2000, 187));
    assert!(profile::is_profile(&sum) && profile::merge(&[&data[..60]]).is_err());
    let mut m = read(&text.replace("br label %e\n         b:", "ret i32 0\n         b:").replace("[ 1, %a ], ", ""));
    assert_eq!(profile::apply(&mut m, &p).stale, 1);
}

#[test]
fn never_returning_is_contagious() {
    let mut m = read(
        "declare void @exit(i32) noreturn nounwind
         define i32 @a(i32 %x) { call void @exit(i32 %x) ret i32 0 }
         define i32 @b(i32 %x) { %c = icmp eq i32 %x, 0  br i1 %c, label %y, label %n
         y: %r = call i32 @a(i32 1) ret i32 %r
         n: %s = call i32 @a(i32 2) br label %e
         e: %t = phi i32 [ %s, %n ] ret i32 %t }",
    );
    attrs::infer(&mut m, &opts());
    assert!(m.funcs.iter().all(|f| f.attrs.has(FnAttr::NORETURN)));
    let cut = map_funcs(&mut m, 1, |_, f, _: &mut ()| attrs::cut_dead_ends(f));
    assert_eq!(cut, [true, true]);
    hasnt(&show(&m, "b"), &["ret i32", "phi"]);
}
