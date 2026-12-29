; `s[i] = 0; for (j..) if (r[j] != -1) s[i] ^= t[..]`: s[i] is a valid place, it was just written, and nobody else sees s: it lives in a register during the
; loop and is written once after it (Reed-Solomon; clang does it too). Also what must stay: a place seen by a call in the loop, a place that is not
; the one written before, a pointer of the caller (another thread could see a store that should not happen).
@r = global [16 x i32] [i32 3, i32 -1, i32 7, i32 -1, i32 -1, i32 2, i32 9, i32 -1, i32 4, i32 6, i32 -1, i32 1, i32 -1, i32 8, i32 5, i32 -1], align 16
@fmt = private constant [13 x i8] c"%x %x %x %x\0A\00"
@seen = global i32 0
declare i32 @printf(ptr, ...)
define i32 @cells(i32 %k) noinline {
entry:
  %s = alloca [32 x i32], align 16
  br label %outer
outer:
  %i = phi i64 [ 0, %entry ], [ %i1, %next ]
  %h = phi i32 [ %k, %entry ], [ %h2, %next ]
  %p = getelementptr [32 x i32], ptr %s, i64 0, i64 %i
  store i32 0, ptr %p, align 4
  br label %inner
inner:
  %j = phi i64 [ 0, %outer ], [ %j1, %cont ]
  %rp = getelementptr [16 x i32], ptr @r, i64 0, i64 %j
  %v = load i32, ptr %rp, align 4
  %c = icmp eq i32 %v, -1
  br i1 %c, label %cont, label %do
do:
  %t = trunc i64 %i to i32
  %a = add i32 %t, 3
  %m = mul i32 %v, %a
  %o = load i32, ptr %p, align 4
  %x = xor i32 %o, %m
  store i32 %x, ptr %p, align 4
  br label %cont
cont:
  %j1 = add i64 %j, 1
  %e = icmp eq i64 %j1, 16
  br i1 %e, label %next, label %inner
next:
  %l = load i32, ptr %p, align 4
  %h1 = mul i32 %h, 31
  %h2 = add i32 %h1, %l
  %i1 = add i64 %i, 1
  %f = icmp eq i64 %i1, 32
  br i1 %f, label %out, label %outer
out:
  %q = getelementptr [32 x i32], ptr %s, i64 0, i64 9
  %w = load i32, ptr %q
  %z = xor i32 %w, %h2
  ret i32 %z
}
define void @look(ptr %p) noinline {
  %v = load i32, ptr %p
  %s = load i32, ptr @seen
  %m = mul i32 %s, 31
  %n = add i32 %m, %v
  store i32 %n, ptr @seen
  ret void
}
define i32 @called(i64 %i) noinline {
entry:
  %s = alloca [32 x i32], align 16
  %p = getelementptr [32 x i32], ptr %s, i64 0, i64 %i
  store i32 1, ptr %p, align 4
  br label %l
l:
  %j = phi i32 [ 0, %entry ], [ %j1, %n ]
  %b = and i32 %j, 1
  %c = icmp eq i32 %b, 0
  br i1 %c, label %n, label %d
d:
  %o = load i32, ptr %p, align 4
  %x = add i32 %o, %j
  store i32 %x, ptr %p, align 4
  br label %n
n:
  call void @look(ptr %p)
  %j1 = add i32 %j, 1
  %e = icmp eq i32 %j1, 10
  br i1 %e, label %out, label %l
out:
  %r = load i32, ptr %p
  %sv = load i32, ptr @seen
  %y = add i32 %r, %sv
  ret i32 %y
}
; The store under the condition never happens: the place may not even be ours.
define i32 @other(ptr %p, i64 %i, i32 %n) noinline {
entry:
  %a = getelementptr i32, ptr %p, i64 0
  store i32 5, ptr %a
  %q = getelementptr i32, ptr %p, i64 %i
  br label %l
l:
  %j = phi i32 [ 0, %entry ], [ %j1, %k ]
  %c = icmp ugt i32 %j, %n
  br i1 %c, label %d, label %k
d:
  %o = load i32, ptr %q, align 4
  %x = add i32 %o, %j
  store i32 %x, ptr %q, align 4
  br label %k
k:
  %j1 = add i32 %j, 1
  %e = icmp eq i32 %j1, 10
  br i1 %e, label %out, label %l
out:
  %r = load i32, ptr %a
  ret i32 %r
}
define i32 @main() {
  %m = alloca i32
  %a = call i32 @cells(i32 7)
  %b = call i32 @called(i64 5)
  %c = call i32 @other(ptr %m, i64 1152921504606846976, i32 100)
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 0)
  ret i32 0
}
