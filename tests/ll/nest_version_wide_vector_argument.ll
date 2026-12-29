; nest: a vector of 256 bits made before a loop that gets an AVX2 copy. Baseline code passes it in two registers, AVX2 code expects one: such a
; loop gets no copy. Prints 36 72 108 144 180 216 252 288 1200 (the last one is what the loop itself computes).
target triple = "x86_64-unknown-linux-gnu"
@a = global [4096 x i32] zeroinitializer, align 16
@w = global [8 x i32] [i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8], align 16
@fmt = constant [28 x i8] c"%d %d %d %d %d %d %d %d %d\0A\00"
declare i32 @printf(ptr, ...)
define i32 @main() {
entry:
  %v = load <8 x i32>, ptr @w, align 16
  %x = mul <8 x i32> %v, <i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3, i32 3>
  br label %outer
outer:
  %n = phi i64 [ 0, %entry ], [ %n1, %next ]
  %s = phi <8 x i32> [ zeroinitializer, %entry ], [ %s1, %next ]
  br label %loop
loop:
  %i = phi i64 [ 0, %outer ], [ %i1, %loop ]
  %p = getelementptr i32, ptr @a, i64 %i
  %y = load i32, ptr %p, align 4
  %z = add i32 %y, 100
  store i32 %z, ptr %p, align 4
  %i1 = add nuw nsw i64 %i, 1
  %c = icmp ult i64 %i1, 4096
  br i1 %c, label %loop, label %next
next:
  %s1 = add <8 x i32> %s, %x
  %n1 = add nuw nsw i64 %n, 1
  %d = icmp ult i64 %n1, 12
  br i1 %d, label %outer, label %exit
exit:
  %e0 = extractelement <8 x i32> %s1, i32 0
  %e1 = extractelement <8 x i32> %s1, i32 1
  %e2 = extractelement <8 x i32> %s1, i32 2
  %e3 = extractelement <8 x i32> %s1, i32 3
  %e4 = extractelement <8 x i32> %s1, i32 4
  %e5 = extractelement <8 x i32> %s1, i32 5
  %e6 = extractelement <8 x i32> %s1, i32 6
  %e7 = extractelement <8 x i32> %s1, i32 7
  %l = load i32, ptr getelementptr (i8, ptr @a, i64 400), align 4
  %r = call i32 (ptr, ...) @printf(ptr @fmt, i32 %e0, i32 %e1, i32 %e2, i32 %e3, i32 %e4, i32 %e5, i32 %e6, i32 %e7, i32 %l)
  ret i32 0
}
