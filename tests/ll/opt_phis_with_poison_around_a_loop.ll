; What a loop inside read last, or nothing when it did not run: that is what the turn before read, not this one. Found by bench/zeus-small.

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"
@m = global [256 x i8] c"\64\F2\15\93\8B\D9\F2\E4\B5\FF\01\00\00\00\00\00\00\00\FC\40\00\00\00\00\8A\FF\7F\7F\00\0D\03\01\25\06\89\C0\F7\13\64\5F\FC\FC\01\01\7F\03\04\00\00\00\80\BF\00\00\80\40\00\00\00\00\00\00\00\00\00\7F\7F\01\7F\10\01\0F\2F\C0\10\00\00\00\00\00\00\00\99\C1\8C\2E\BA\3D\00\00\00\04\00\02\00\00\92\00\85\F7\FF\FF\01\00\06\00\00\00\01\00\00\00\00\00\C0\56\60\E6\C4\41\85\EB\69\C0\A6\9B\3C\C0\0A\00\00\00\0E\00\00\00\E2\15\AA\32\65\6D\17\75\25\3A\E9\E9\E3\3B\7E\C1\3F\F6\01\0A\24\06\4E\00\E3\FF\FF\FF\FF\FF\FF\FF\EB\0E\1C\37\0F\E1\2A\88\0D\00\00\00\7F\00\00\00\BC\C7\91\7F\FE\D3\D6\43\00\00\00\80\00\00\00\00\00\00\80\7F\60\D2\00\4C\32\50\87\F5\2F\F3\49\AC\00\00\00\00\73\68\41\C0\FF\C4\FF\7F\FF\7F\D8\67\FF\FF\FF\FF\10\00\00\00\00\40\00\00\FF\7F\02\00\49\5C\EB\42\4B\99\92\37", align 64
@sure = constant [256 x i8] c"\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF\FF"
@fl = constant [5 x i8] c"%lx\0A\00"
@fb = constant [5 x i8] c"%02x\00"
declare i32 @printf(ptr, ...)
declare i32 @puts(ptr)
@no = constant [1 x i8] zeroinitializer
define i64 @f(i64 %x, i64 %y, ptr %p, ptr %q) noinline {
s:
  %v29 = fptosi double 0x7FF0000000000000 to i48
  br label %h30
h30:
  %v30 = phi i64 [0, %s], [%k30, %e36]
  %v32 = phi i48 [%v29, %s], [%v37, %e36]
  %g35 = getelementptr inbounds [8 x i8], ptr %q, i64 %v30
  %v35 = load i64, ptr %g35, align 4
  %m36 = and i64 %v35, 7
  %n36 = add nuw nsw i64 %m36, 1
  br label %h36
h36:
  %v36 = phi i64 [0, %h30], [%k36, %h36]
  %v37 = phi i48 [%v32, %h30], [%v48, %h36]
  %g48 = getelementptr inbounds [4 x i8], ptr %q, i64 %v30
  %o48 = getelementptr inbounds i8, ptr %g48, i64 16
  %v48 = load i48, ptr %o48, align 2
  %k36 = add nuw nsw i64 %v36, 1
  %l36 = icmp ult i64 %k36, %n36
  br i1 %l36, label %h36, label %e36
e36:
  %k30 = add nuw nsw i64 %v30, 1
  %l30 = icmp ult i64 %k30, 11
  br i1 %l30, label %h30, label %e30
e30:
  %o59 = getelementptr inbounds i8, ptr %q, i64 28
  %v59 = load i8, ptr %o59, align 4
  %v69 = icmp sge i48 %v32, 0
  br i1 %v69, label %a79, label %b79
a79:
  br label %j79
b79:
  br label %j79
j79:
  %v78 = phi i8 [0, %a79], [%v59, %b79]
  %v80 = sext i8 %v78 to i64
  ret i64 %v80
}
define i32 @main() {
  %r = call i64 @f(i64 4194303, i64 1, ptr @m, ptr getelementptr (i8, ptr @m, i64 128))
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

