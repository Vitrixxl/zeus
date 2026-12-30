; `(x >> 1) <= -1` on 128 bits is always true, and gave false. Found by bench/zeus-small.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [128 x i8] c"\1D\BA\ED\04\15\F8\61\72\CE\18\95\94\B8\D4\C3\3C\30\65\18\05\16\01\E6\D6\48\F0\85\68\3B\4F\3B\D5\22\48\A7\AC\C5\01\D7\69\AE\2B\A7\B4\7B\9B\2A\10\3A\D3\7E\F1\4A\E7\B0\B1\63\F4\77\A8\88\78\7E\7B\16\51\3C\4E\1E\8F\D6\C7\8E\FC\7C\39\24\B9\96\32\2D\D8\AB\90\D2\92\EE\61\52\B7\64\55\47\65\CB\2D\3F\31\EA\D6\81\19\66\3F\25\76\37\E7\CA\0F\E8\6B\22\A2\98\33\4B\AB\EB\15\12\0F\29\0A\80\56\3F\DD", align 64
@sure = constant [128 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr %p, ptr %q) noinline {
s:
  %v4 = sext i64 %y to i128
  %v6 = lshr i128 %v4, 1
  %v15 = icmp ule i128 %v6, -1
  %v25 = zext i1 %v15 to i8
  %o26 = getelementptr inbounds i8, ptr %q, i64 49
  store i8 %v25, ptr %o26, align 1
  ret i64 %x
}
define i32 @main() {
  %r = call i64 @f(i64 18014398509481984, i64 -1, ptr @m, ptr getelementptr (i8, ptr @m, i64 64))
  %r1 = select i1 true, i64 %r, i64 0
  call i32 (ptr, ...) @printf(ptr @fl, i64 %r1)
  br label %h
h:
  %i = phi i64 [0, %0], [%j, %h]
  %a = getelementptr i8, ptr @m, i64 %i
  %b = getelementptr i8, ptr @sure, i64 %i
  %c = load i8, ptr %a
  %d = load i8, ptr %b
  %e = and i8 %c, %d
  %z = zext i8 %e to i32
  call i32 (ptr, ...) @printf(ptr @fb, i32 %z)
  %j = add i64 %i, 1
  %k = icmp ult i64 %j, 128
  br i1 %k, label %h, label %x
x:
  call i32 @puts(ptr @no)
  ret i32 0
}

