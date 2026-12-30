; `c + 255` where c is a carry: its own carry is c, but the sum is read too. Found by bench/zeus-small.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [128 x i8] c"\F3\42\52\FD\0B\1D\DB\B7\76\9F\AC\52\B0\2C\50\03\CC\DE\F1\51\4F\68\7C\6F\1D\41\95\C4\EF\36\F4\27\6C\B2\37\09\4A\13\DE\A9\AF\0A\8D\E1\84\32\C1\09\CA\D8\F3\D0\5E\E8\9B\07\06\D9\5E\A2\C6\AF\A1\0D\16\52\35\A7\AD\30\E0\65\8C\A1\8D\00\79\D8\FC\8E\78\57\F7\D4\FA\54\B1\A0\F3\82\69\18\A3\C8\20\48\F6\B5\C5\F3\0C\DB\EF\A7\89\5A\D4\91\7A\67\94\B5\36\06\C9\00\2A\41\A3\6F\33\1D\1D\2E\91\01\26\9D", align 64
@sure = constant [128 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr %p, ptr %q) noinline {
s:
  %w4 = call { i8, i1 } @llvm.usub.with.overflow.i8(i8 0, i8 0)
  %v4 = extractvalue { i8, i1 } %w4, 1
  %v7 = zext i1 %v4 to i8
  %w10 = call { i8, i1 } @llvm.uadd.with.overflow.i8(i8 %v7, i8 -1)
  %v10 = extractvalue { i8, i1 } %w10, 0
  %v11 = sext i8 %v10 to i64
  ret i64 %v11
}
define i32 @main() {
  %r = call i64 @f(i64 19, i64 9223372036854775807, ptr @m, ptr getelementptr (i8, ptr @m, i64 64))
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
declare { i8, i1 } @llvm.usub.with.overflow.i8(i8, i8)
declare { i8, i1 } @llvm.uadd.with.overflow.i8(i8, i8)
