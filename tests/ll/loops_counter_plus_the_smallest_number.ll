; A counter plus -2^63, stored: strength reduction took it for the counter after its step. Found by bench/zeus-small.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [256 x i8] c"\64\8C\E4\9B\12\19\D0\4B\C7\A2\96\E2\A3\49\DA\E8\43\6E\E9\5B\28\D9\48\57\52\1A\59\D2\F1\ED\73\42\01\06\E4\B0\88\D7\CA\ED\AB\02\2B\24\14\94\5C\B6\78\76\6C\25\CD\F8\F8\EF\21\62\1F\9B\DE\2E\42\92\04\DF\74\B3\61\6C\A3\6D\87\D0\9A\EE\5B\ED\9E\42\55\22\1B\05\88\6D\D8\94\57\98\15\4B\93\2F\07\37\18\F8\DF\61\09\E5\AD\94\6F\BF\9A\14\D1\74\CE\61\D3\71\FB\74\4A\5F\0F\56\23\E3\C3\E1\43\E6\C5\BF\33\1F\BC\DD\DA\E0\69\AE\23\88\70\79\27\15\02\67\29\DA\8E\08\A8\CC\9A\8B\E8\0E\0E\3D\93\38\D9\CC\EA\97\9E\93\F8\1F\5D\B1\9F\72\8F\44\74\C9\21\DF\62\F0\29\0D\4E\0E\F4\69\40\2C\B3\4B\E9\94\4C\4F\8E\E4\F0\D0\59\17\61\19\5D\A9\52\F6\31\86\9B\DE\B1\CB\D2\17\7C\D2\37\B8\99\94\98\B8\13\DD\81\D0\6F\85\3D\D6\17\02\0A\5A\9F\0B\26\FA\97\7F\29\63\40\D6\15\2A\85\05\29\A2\E2\01\D7\98\37\37\63\DF", align 64
@sure = constant [256 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr %p, ptr %q) noinline {
s:
  %o2 = getelementptr inbounds i8, ptr %q, i64 16
  %v2 = load i64, ptr %o2, align 16
  %m3 = and i64 %v2, 63
  %n3 = add nuw nsw i64 %m3, 1
  br label %h3
h3:
  %v3 = phi i64 [0, %s], [%k3, %h3]
  %v9 = add i64 %v3, -9223372036854775808
  %i12 = and i64 %v9, 31
  %g12 = getelementptr inbounds [2 x i8], ptr %q, i64 %i12
  %o12 = getelementptr inbounds i8, ptr %g12, i64 7
  store i64 %v9, ptr %o12, align 1
  %k3 = add nuw nsw i64 %v3, 1
  %l3 = icmp ult i64 %k3, %n3
  br i1 %l3, label %h3, label %e3
e3:
  ret i64 %x
}
define i32 @main() {
  %r = call i64 @f(i64 0, i64 6, ptr @m, ptr getelementptr (i8, ptr @m, i64 128))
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
  %k = icmp ult i64 %j, 256
  br i1 %k, label %h, label %x
x:
  call i32 @puts(ptr @no)
  ret i32 0
}

