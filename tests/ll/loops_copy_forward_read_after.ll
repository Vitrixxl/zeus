; The loop copies an array over itself, and what it read last is used after: a memmove before the loop would have written over it. Found by bench/zeus-small.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [256 x i8] c"\33\BD\E0\E5\98\C3\B8\99\37\9E\D5\72\9E\F7\73\78\E7\F6\F9\40\85\F1\34\5D\EB\E9\82\03\D7\C5\7F\40\74\61\52\A0\B2\4B\01\E7\11\46\FC\1A\D3\25\6E\12\F3\B2\59\F8\53\58\5A\46\96\99\CF\10\07\A6\3F\AE\A7\F6\4D\CB\31\2B\12\FD\F6\4B\4F\B9\24\8B\E9\0F\5D\F4\9D\15\4A\F1\78\61\C7\3B\66\82\D6\8C\0E\C5\71\0D\10\52\33\77\C6\23\40\F7\A3\31\C5\58\8B\CE\A4\72\7E\DC\FB\2B\7E\E4\86\F0\F9\51\07\3C\E9\1B\F1\C3\91\5D\09\B8\EC\AA\A7\77\24\27\68\7B\B0\8B\54\DE\0F\B5\96\8C\9A\F1\88\78\6C\16\C9\74\C7\70\68\25\84\7E\75\DB\D5\FF\67\AD\8F\38\B0\A0\A6\7F\5E\95\8A\93\D0\21\91\D5\94\12\84\10\C1\7D\3F\52\4E\C9\9D\79\79\6D\06\E4\B9\9B\D2\F9\C7\27\A0\81\AD\43\71\95\E8\0C\49\28\A3\29\08\3B\CB\2C\93\6B\B6\42\E4\D1\9B\2F\1B\F8\D0\42\14\8C\6E\C0\3F\33\33\6C\41\12\DA\5D\CA\3B\E9\6F\F7\97\A1\F8\D7\DD", align 64
@sure = constant [256 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr %p, ptr %q) noinline {
s:
  br label %h24
h24:
  %v24 = phi i64 [0, %s], [%k24, %h24]
  %v25 = phi i33 [0, %s], [%v40, %h24]
  %g31 = getelementptr inbounds [4 x i8], ptr %p, i64 %v24
  %o31 = getelementptr inbounds i8, ptr %g31, i64 8
  %v31 = load i32, ptr %o31, align 4
  %g38 = getelementptr inbounds [4 x i8], ptr %p, i64 %v24
  %o38 = getelementptr inbounds i8, ptr %g38, i64 1
  store i32 %v31, ptr %o38, align 1
  %v40 = zext i32 %v31 to i33
  %k24 = add nuw nsw i64 %v24, 1
  %l24 = icmp ult i64 %k24, 10
  br i1 %l24, label %h24, label %e24
e24:
  %v61 = zext i33 %v25 to i64
  %i62 = and i64 %v61, 15
  %g62 = getelementptr inbounds [8 x i8], ptr %p, i64 %i62
  store i64 %v61, ptr %g62, align 8
  ret i64 %x
}
define i32 @main() {
  %r = call i64 @f(i64 274877906944, i64 1, ptr @m, ptr getelementptr (i8, ptr @m, i64 4))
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

