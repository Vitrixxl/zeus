; A switch on a state in a loop: one case gives as next state a value chosen before the loop, which is not the state. Found by bench/zeus-small.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [256 x i8] c"\46\17\5D\74\D1\45\A7\3F\D6\25\2C\C8\4C\8D\25\05\00\00\A0\DE\74\A0\D4\41\00\00\00\C0\00\00\A4\40\7E\0D\68\97\D0\97\5D\0B\00\00\00\00\00\80\32\C0\C6\FF\FF\FF\FF\FF\FF\FF\00\00\00\00\00\00\00\80\E5\65\26\1E\44\9A\41\5B\01\C6\40\0F\8D\8F\8E\3E\8A\2D\00\04\9E\FF\0E\00\BD\DE\81\91\14\43\E3\67\00\00\40\8E\F7\B6\CC\41\00\08\FF\7F\CA\FF\3F\00\8B\FF\FF\03\D5\1E\08\00\7F\00\00\00\0C\7F\FF\08\00\00\00\00\00\00\F0\7F\FF\7F\00\00\00\00\9E\DE\02\00\B9\FF\01\00\AD\FF\00\00\00\80\54\E3\E5\BF\00\00\00\00\09\F3\E7\5D\00\00\7E\41\79\E9\9E\C0\00\00\00\00\6A\89\D2\5C\44\8B\9C\C0\25\49\12\3D\02\40\C0\00\D9\5B\10\11\00\00\00\00\00\00\F0\3F\06\00\00\00\00\00\00\00\00\00\04\00\00\FF\FF\FF\CC\F8\5E\9E\63\40\4D\D2\45\F8\0E\95\68\76\E8\DB\00\00\00\00\00\00\08\40\00\00\80\3F\00\00\80\7F", align 64
@sure = constant [256 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr %p, ptr %q) noinline {
s:
  %m2 = and i64 %y, 7
  %n2 = add nuw nsw i64 %m2, 1
  br label %h2
h2:
  %v2 = phi i64 [0, %s], [%k2, %h2]
  %v3 = phi i64 [%x, %s], [0, %h2]
  %k2 = add nuw nsw i64 %v2, 1
  %l2 = icmp ult i64 %k2, %n2
  br i1 %l2, label %h2, label %e2
e2:
  %v10 = load i64, ptr %q, align 64
  %m11 = and i64 %v3, 31
  %n11 = add nuw nsw i64 %m11, 1
  br label %h11
h11:
  %v11 = phi i64 [0, %e2], [%k11, %h11]
  %v12 = phi i64 [%v10, %e2], [%y, %h11]
  %k11 = add nuw nsw i64 %v11, 1
  %l11 = icmp ult i64 %k11, %n11
  br i1 %l11, label %h11, label %e11
e11:
  br label %h21
h21:
  %v21 = phi i64 [0, %e11], [%k21, %j30]
  %v22 = phi i64 [%y, %e11], [%v30, %j30]
  switch i64 %v22, label %d30 [i64 10, label %c30.0 i64 11, label %c30.1 i64 12, label %c30.2]
c30.0:
  br label %j30
c30.1:
  br label %j30
c30.2:
  br label %j30
d30:
  br label %j30
j30:
  %v30 = phi i64 [%v10, %c30.0], [0, %c30.1], [%v12, %c30.2], [0, %d30]
  %k21 = add nuw nsw i64 %v21, 1
  %l21 = icmp ult i64 %k21, 9
  br i1 %l21, label %h21, label %e21
e21:
  ret i64 %v22
}
define i32 @main() {
  %r = call i64 @f(i64 16, i64 10, ptr @m, ptr getelementptr (i8, ptr @m, i64 128))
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

