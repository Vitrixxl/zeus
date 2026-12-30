; -fstack-protector: functions that look at the secret word and give their result all the same: in rax, rdx and rcx, in xmm0, after a tail call through a register,
; with an alloca of variable size, a big frame, a va_list. `none` has nothing to protect; `never` does not return. Prints 1 2 3 4 5 6 7 8.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@fmt = private constant [28 x i8] c"%ld %ld %ld %g %ld %ld %ld \00"
@last = private constant [5 x i8] c"%ld\0A\00"
@hold = global ptr null
declare i32 @printf(ptr, ...)
declare void @exit(i32)
declare void @llvm.va_start.p0(ptr)
declare void @llvm.va_end.p0(ptr)

define void @fill(ptr %p, i8 %v) noinline {
  store volatile i8 %v, ptr %p
  ret void
}
define i64 @chars(i64 %x) ssp noinline {
  %a = alloca [8 x i8]
  call void @fill(ptr %a, i8 1)
  %v = load volatile i8, ptr %a
  %w = zext i8 %v to i64
  %r = mul i64 %x, %w
  ret i64 %r
}
define { i64, i64, i64 } @three(i64 %x) sspstrong noinline {
  %a = alloca { i32, [1 x i32] }
  call void @fill(ptr %a, i8 0)
  %v = load volatile i8, ptr %a
  %w = zext i8 %v to i64
  %x1 = add i64 %x, %w
  %x2 = add i64 %x1, 1
  %r0 = insertvalue { i64, i64, i64 } poison, i64 %w, 0
  %r1 = insertvalue { i64, i64, i64 } %r0, i64 %x1, 1
  %r2 = insertvalue { i64, i64, i64 } %r1, i64 %x2, 2
  ret { i64, i64, i64 } %r2
}
define double @float(double %x) sspreq noinline {
  %r = fadd double %x, 1.0
  ret double %r
}
define i64 @sum(i64 %a, i64 %b, i64 %c, i64 %d, i64 %e, i64 %f) noinline {
  %1 = add i64 %a, %b
  %2 = add i64 %1, %c
  %3 = add i64 %2, %d
  %4 = add i64 %3, %e
  %5 = add i64 %4, %f
  ret i64 %5
}
define i64 @tail(ptr %f, i64 %x) sspstrong noinline {
  %a = alloca i64
  store volatile ptr %a, ptr @hold
  store volatile i64 0, ptr %a
  %r = tail call i64 %f(i64 %x, i64 0, i64 0, i64 0, i64 0, i64 0)
  ret i64 %r
}
define i64 @moving(i64 %n) ssp noinline {
  %a = alloca i8, i64 %n
  %b = alloca [9000 x i8], align 64
  call void @fill(ptr %a, i8 6)
  call void @fill(ptr %b, i8 0)
  %v = load volatile i8, ptr %a
  %w = load volatile i8, ptr %b
  %s = add i8 %v, %w
  %r = zext i8 %s to i64
  ret i64 %r
}
define i64 @many(i64 %n, ...) sspstrong noinline {
  %l = alloca [24 x i8], align 8
  call void @llvm.va_start.p0(ptr %l)
  %q = getelementptr i8, ptr %l, i64 16
  %area = load ptr, ptr %q
  %second = getelementptr i8, ptr %area, i64 8
  %v = load i64, ptr %second
  call void @llvm.va_end.p0(ptr %l)
  ret i64 %v
}
define i64 @none(i64 %x) sspstrong noinline {
  %a = alloca i64
  store volatile i64 %x, ptr %a
  %r = load volatile i64, ptr %a
  ret i64 %r
}
define void @never() sspreq noinline noreturn {
  call void @exit(i32 0)
  unreachable
}
define i32 @main() sspreq {
  %a = call i64 @chars(i64 1)
  %t = call { i64, i64, i64 } @three(i64 2)
  %b = extractvalue { i64, i64, i64 } %t, 1
  %c = extractvalue { i64, i64, i64 } %t, 2
  %d = call double @float(double 3.0)
  %e = call i64 @tail(ptr @sum, i64 5)
  %f = call i64 @moving(i64 5000)
  %g = call i64 (i64, ...) @many(i64 1, i64 7)
  call i32 (ptr, ...) @printf(ptr @fmt, i64 %a, i64 %b, i64 %c, double %d, i64 %e, i64 %f, i64 %g)
  %h = call i64 @none(i64 8)
  call i32 (ptr, ...) @printf(ptr @last, i64 %h)
  call void @never()
  ret i32 0
}
