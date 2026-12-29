; loops (scev): `i - n` for a counter that starts at n is 0, 1, 2..., even when n is the smallest number and -n does not exist; `(i + 3) - n` starts at 3.
; The promise of the narrow counter is kept by the `trunc` that replaces it. Prints 60 220 60 60.
target triple = "x86_64-pc-linux-gnu"
@t = global [8 x i32] [i32 10, i32 20, i32 30, i32 40, i32 50, i32 60, i32 70, i32 80], align 16
@fmt = constant [13 x i8] c"%d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @from(i32 %n, i32 %e, i32 %more) noinline {
entry:
  %g = icmp slt i32 %n, %e
  br i1 %g, label %l, label %x
l:
  %i = phi i32 [ %n, %entry ], [ %i1, %l ]
  %s = phi i32 [ 0, %entry ], [ %s1, %l ]
  %w = sext i32 %i to i64
  store volatile i64 %w, ptr @sink
  %k = sub nsw i32 %i, %n
  %b = sext i32 %k to i64
  %q = getelementptr inbounds i32, ptr @t, i64 %b
  %u = load i32, ptr %q, align 4
  %s1 = add i32 %s, %u
  %i1 = add nsw i32 %i, 1
  %c = icmp slt i32 %i1, %e
  br i1 %c, label %l, label %x
x:
  %r = phi i32 [ 0, %entry ], [ %s1, %l ]
  ret i32 %r
}
define i32 @ahead(i32 %n, i32 %e) noinline {
entry:
  %a = add nsw i32 %n, 3
  %g = icmp slt i32 %a, %e
  br i1 %g, label %l, label %x
l:
  %i = phi i32 [ %a, %entry ], [ %i1, %l ]
  %s = phi i32 [ 0, %entry ], [ %s1, %l ]
  %w = sext i32 %i to i64
  store volatile i64 %w, ptr @sink
  %k = sub nsw i32 %i, %n
  %b = sext i32 %k to i64
  %q = getelementptr inbounds i32, ptr @t, i64 %b
  %u = load i32, ptr %q, align 4
  %s1 = add i32 %s, %u
  %i1 = add nsw i32 %i, 1
  %c = icmp slt i32 %i1, %e
  br i1 %c, label %l, label %x
x:
  %r = phi i32 [ 0, %entry ], [ %s1, %l ]
  ret i32 %r
}
@sink = global i64 0
define i32 @main() {
  %a = call i32 @from(i32 -2147483648, i32 -2147483645, i32 0)
  %b = call i32 @ahead(i32 -2147483648, i32 -2147483641)
  %c = call i32 @from(i32 2147483640, i32 2147483643, i32 0)
  %d = call i32 @from(i32 -1, i32 2, i32 0)
  %p = call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret i32 0
}
