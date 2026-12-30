; Two arrays that may be one, in the turns of an outer loop taken three by three: the store to the first, always at the same place, was kept for later and went after those to the second. Found by bench/zeus-small.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [256 x i8] c"\42\7B\57\86\72\C2\16\50\2F\D8\94\B2\EB\C2\02\FA\AF\25\AF\D9\BF\E4\69\D2\8C\8D\7E\4A\75\B3\23\E4\E0\F9\A9\86\9B\56\0D\85\44\8E\5D\82\12\D6\71\2E\10\46\9D\3E\45\B3\52\9E\8F\C5\C5\10\28\2F\43\9F\6F\11\49\2A\B2\38\2B\E1\57\B1\A5\21\68\44\16\C1\8E\FD\52\99\22\39\14\C7\2B\94\73\36\BD\AE\F3\29\D5\EC\9B\7F\DE\D1\F0\15\42\4C\C0\22\9E\74\29\27\8D\54\5A\59\C1\05\59\B7\A0\0C\91\9A\09\14\52\21\B4\23\52\59\F6\D2\63\50\CB\4F\6D\71\F5\42\8C\3E\43\8D\0B\6C\5A\3B\A8\C1\C4\DB\3A\09\E2\D0\C1\BE\73\06\88\C7\5A\B8\8C\80\FF\02\48\B7\CA\3E\DF\BF\D4\CD\F9\DB\40\AF\C3\33\E7\C2\69\7B\2F\9B\AF\BF\B3\41\92\05\E8\2D\7E\42\BE\2E\B9\79\F0\D1\76\F4\EC\3A\AF\90\8B\D1\A3\02\A0\79\FF\A3\1C\F2\8A\AE\4E\42\0F\D8\6C\9F\1B\D6\57\AB\7D\37\F4\8B\99\DA\F2\74\DA\93\CB\66\F6\33\11\9D\E9\F6\E4\88\01\D9", align 64
@sure = constant [256 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr noalias %p, ptr noalias %q) noinline {
s:
  br label %h3
h3:
  %v3 = phi i64 [0, %s], [%k3, %e6]
  %v4 = phi i16 [0, %s], [%v8, %e6]
  %m6 = and i64 %y, 1
  %n6 = add nuw nsw i64 %m6, 1
  br label %h6
h6:
  %v6 = phi i64 [0, %h3], [%k6, %h6]
  %v7 = phi i1 [false, %h3], [false, %h6]
  %v8 = phi i16 [%v4, %h3], [%v8, %h6]
  %g10.1 = getelementptr inbounds [8 x i8], ptr %q, i64 %v6
  %o10.1 = getelementptr inbounds i8, ptr %g10.1, i64 32
  store i64 %x, ptr %o10.1, align 1
  %k6 = add nuw nsw i64 %v6, 1
  %l6 = icmp ult i64 %k6, %n6
  br i1 %l6, label %h6, label %e6
e6:
  %b26.2 = select i1 %v7, ptr %q, ptr %p
  %i26.2 = and i64 %x, 15
  %g26.2 = getelementptr inbounds [8 x i8], ptr %b26.2, i64 %i26.2
  store i64 %x, ptr %g26.2, align 2
  %b28.3 = select i1 false, ptr %p, ptr %p
  %i28.3 = and i64 %v3, 7
  %g28.3 = getelementptr inbounds [8 x i8], ptr %b28.3, i64 %i28.3
  %o28.3 = getelementptr inbounds i8, ptr %g28.3, i64 40
  store i64 %v3, ptr %o28.3, align 8
  %k3 = add nuw nsw i64 %v3, 1
  %l3 = icmp ult i64 %k3, 3
  br i1 %l3, label %h3, label %e3
e3:
  ret i64 %x
}
define i32 @main() {
  %r = call i64 @f(i64 7, i64 -63, ptr @m, ptr getelementptr (i8, ptr @m, i64 128))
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

