; The address used after the loop is that of the last turn, computed from what the turn before read. Found by bench/zeus-small (-march=native).
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [128 x i8] c"\F9\5F\C1\31\DA\94\C4\BE\73\7B\31\8C\B4\62\C2\19\95\70\07\0D\FE\0E\C3\6F\94\0E\3A\DE\87\91\C5\95\46\C1\A6\7B\6E\75\AD\DA\25\81\FA\51\03\90\B6\B4\38\BD\38\9D\A7\F1\05\0B\F4\0C\F4\E2\E8\FA\B6\47\40\5F\28\42\45\63\75\7C\74\17\24\AC\E9\75\4B\DC\D5\89\D8\8F\EB\10\5A\70\7C\92\83\DE\AB\8E\6B\C4\57\BE\B4\15\85\E6\A8\FB\74\F0\2C\D4\C2\40\C8\2A\C7\70\F4\D7\AB\3E\65\57\DF\D2\8F\33\C4\96\1F\31", align 64
@sure = constant [128 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr %p, ptr %q) noinline {
s:
  %m6 = and i64 %y, 7
  %n6 = add nuw nsw i64 %m6, 1
  br label %h6
h6:
  %v6 = phi i64 [0, %s], [%k6, %h6]
  %v7 = phi i64 [%y, %s], [%v6, %h6]
  %v8 = phi double [0x0000000000000000, %s], [%v10, %h6]
  %i10 = and i64 %v7, 7
  %g10 = getelementptr inbounds [8 x i8], ptr %p, i64 %i10
  %v10 = load double, ptr %g10, align 1
  %k6 = add nuw nsw i64 %v6, 1
  %l6 = icmp ult i64 %k6, %n6
  br i1 %l6, label %h6, label %e6
e6:
  %i19 = and i64 %v7, 7
  %g19 = getelementptr inbounds [8 x i8], ptr %p, i64 %i19
  store double %v8, ptr %g19, align 8
  ret i64 %x
}
define i32 @main() {
  %r = call i64 @f(i64 8388607, i64 -1, ptr @m, ptr getelementptr (i8, ptr @m, i64 16))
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

