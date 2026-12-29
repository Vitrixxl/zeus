; `(a + b) + m` where b has just been computed is done as `(a + m) + b` (x64: chain.rs), and `a + -b` as `a - b`. Two rounds of the quarter round
; of BLAKE3, the same on vectors, a sum with a store between its two operations, and signed zeros. Prints the results; LLVM gives the reference.
@fmt = private constant [21 x i8] c"%08x %08x %08x %08x\0A\00"
@m = global [8 x i32] [i32 1, i32 -2, i32 300000000, i32 4, i32 2147483647, i32 -6, i32 7, i32 -2147483648], align 16
declare i32 @printf(ptr, ...)
declare i32 @llvm.fshl.i32(i32, i32, i32)
define void @round(ptr %s, ptr %m) noinline {
entry:
  %bp = getelementptr i32, ptr %s, i64 1
  %cp = getelementptr i32, ptr %s, i64 2
  %dp = getelementptr i32, ptr %s, i64 3
  %a0 = load i32, ptr %s
  %b0 = load i32, ptr %bp
  %c0 = load i32, ptr %cp
  %d0 = load i32, ptr %dp
  br label %loop
loop:
  %i = phi i64 [ 0, %entry ], [ %j, %loop ]
  %a = phi i32 [ %a0, %entry ], [ %a4, %loop ]
  %b = phi i32 [ %b0, %entry ], [ %b4, %loop ]
  %c = phi i32 [ %c0, %entry ], [ %c2, %loop ]
  %d = phi i32 [ %d0, %entry ], [ %d4, %loop ]
  %p = getelementptr i32, ptr %m, i64 %i
  %x = load i32, ptr %p
  %q = getelementptr i32, ptr %p, i64 1
  %y = load i32, ptr %q
  %a1 = add i32 %a, %b
  %a2 = add i32 %a1, %x
  %d1 = xor i32 %d, %a2
  %d2 = call i32 @llvm.fshl.i32(i32 %d1, i32 %d1, i32 16)
  %c1 = add i32 %c, %d2
  %b1 = xor i32 %b, %c1
  %b2 = call i32 @llvm.fshl.i32(i32 %b1, i32 %b1, i32 20)
  %a3 = add i32 %a2, %b2
  %a4 = add i32 %y, %a3
  %d3 = xor i32 %d2, %a4
  %d4 = call i32 @llvm.fshl.i32(i32 %d3, i32 %d3, i32 24)
  %c2 = add i32 %c1, %d4
  %b3 = xor i32 %b2, %c2
  %b4 = call i32 @llvm.fshl.i32(i32 %b3, i32 %b3, i32 25)
  %j = add i64 %i, 2
  %e = icmp ult i64 %j, 8
  br i1 %e, label %loop, label %out
out:
  store i32 %a4, ptr %s
  store i32 %b4, ptr %bp
  store i32 %c2, ptr %cp
  store i32 %d4, ptr %dp
  ret void
}
define <4 x i32> @wide(<4 x i32> %a, <4 x i32> %b, ptr %m) noinline {
  %x = load <4 x i32>, ptr %m
  %b1 = mul <4 x i32> %b, <i32 3, i32 5, i32 7, i32 9>
  %s = add <4 x i32> %a, %b1
  %t = add <4 x i32> %s, %x
  %u = xor <4 x i32> %t, %b1
  %v = xor <4 x i32> %u, %a
  ret <4 x i32> %v
}
define i32 @between(ptr %p, i32 %a, i32 %b) noinline {
  %c = mul i32 %b, 77
  %s = add i32 %a, %c
  store i32 5, ptr %p
  %x = load i32, ptr %p
  %t = add i32 %s, %x
  store i32 9, ptr %p
  ret i32 %t
}
define double @minus(double %a, double %b) noinline {
  %n = fneg double %b
  %s = fadd double %a, %n
  ret double %s
}
define double @minus_first(double %a, double %b) noinline {
  %n = fneg double %a
  %s = fadd double %n, %b
  ret double %s
}
define i32 @main() {
  %s = alloca [4 x i32], align 16
  store <4 x i32> <i32 1779033703, i32 -1150833019, i32 1013904242, i32 -1521486534>, ptr %s
  call void @round(ptr %s, ptr @m)
  %v = load <4 x i32>, ptr %s
  call void @show(<4 x i32> %v)
  %w = call <4 x i32> @wide(<4 x i32> %v, <4 x i32> <i32 1, i32 -1, i32 65536, i32 2147483647>, ptr @m)
  call void @show(<4 x i32> %w)
  %b = call i32 @between(ptr %s, i32 40, i32 -3)
  %z = load i32, ptr %s
  %x1 = call double @minus(double 0.0, double 0.0)
  %x2 = call double @minus(double -0.0, double 0.0)
  %x3 = call double @minus_first(double 0.0, double -0.0)
  %x4 = call double @minus_first(double 1.5, double 0.25)
  %y1 = bitcast double %x1 to i64
  %y2 = bitcast double %x2 to i64
  %y3 = bitcast double %x3 to i64
  %y4 = bitcast double %x4 to i64
  %h = xor i64 %y3, %y4
  %h1 = lshr i64 %y1, 32
  %h2 = lshr i64 %y2, 32
  %h3 = lshr i64 %h, 32
  %t1 = trunc i64 %h1 to i32
  %t2 = trunc i64 %h2 to i32
  %t3 = trunc i64 %h3 to i32
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %b, i32 %t1, i32 %t2, i32 %t3)
  ret i32 %z
}
define void @show(<4 x i32> %v) noinline {
  %a = extractelement <4 x i32> %v, i64 0
  %b = extractelement <4 x i32> %v, i64 1
  %c = extractelement <4 x i32> %v, i64 2
  %d = extractelement <4 x i32> %v, i64 3
  call i32 (ptr, ...) @printf(ptr @fmt, i32 %a, i32 %b, i32 %c, i32 %d)
  ret void
}
